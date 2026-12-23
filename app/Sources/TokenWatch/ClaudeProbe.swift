import Foundation

struct ClaudeAPIClient: Sendable {
    let fetchStatus: @Sendable () async throws -> ClaudeAuthStatus
    let refreshToken: @Sendable (ClaudeCredentialResult, ClaudeCredentialLoader) async throws -> ClaudeCredentialResult
    let fetchUsage: @Sendable (String) async throws -> ClaudeUsageResponse

    init(
        fetchStatus: @escaping @Sendable () async throws -> ClaudeAuthStatus = {
            try await ClaudeProbe.liveFetchStatus()
        },
        refreshToken: @escaping @Sendable (ClaudeCredentialResult, ClaudeCredentialLoader) async throws -> ClaudeCredentialResult = { credentials, loader in
            try await ClaudeProbe.liveRefreshToken(credentials, credentialLoader: loader)
        },
        fetchUsage: @escaping @Sendable (String) async throws -> ClaudeUsageResponse = { accessToken in
            try await ClaudeProbe.liveFetchUsage(with: accessToken)
        }
    ) {
        self.fetchStatus = fetchStatus
        self.refreshToken = refreshToken
        self.fetchUsage = fetchUsage
    }
}

struct ClaudeProbe: @unchecked Sendable {
    private let credentialLoader: ClaudeCredentialLoader
    private let accountInfoResolver: ClaudeAccountInfoResolver
    private let apiClient: ClaudeAPIClient

    init(
        credentialLoader: ClaudeCredentialLoader = .init(),
        accountInfoResolver: ClaudeAccountInfoResolver = .init(),
        apiClient: ClaudeAPIClient = .init()
    ) {
        self.credentialLoader = credentialLoader
        self.accountInfoResolver = accountInfoResolver
        self.apiClient = apiClient
    }

    func fetch() async -> ProviderSnapshot {
        do {
            let accountInfo = accountInfoResolver.resolve()
            var credentials = try await loadCredentials()

            let usage: ClaudeUsageResponse
            do {
                usage = try await apiClient.fetchUsage(credentials.oauth.accessToken)
            } catch {
                guard let processError = error as? ProcessRunnerError,
                      shouldRetryAfterAuthenticationError(processError),
                      credentials.source != .environment,
                      Self.hasRefreshToken(credentials) else {
                    throw error
                }

                credentials = try await apiClient.refreshToken(credentials, credentialLoader)
                usage = try await apiClient.fetchUsage(credentials.oauth.accessToken)
            }

            return makeSnapshot(
                from: usage,
                credentials: credentials,
                accountInfo: accountInfo
            )
        } catch {
            return errorSnapshot(for: error)
        }
    }

    func loadCredentials() async throws -> ClaudeCredentialResult {
        let resolution = credentialLoader.resolveCredentials()

        guard var credentials = resolution.credentials else {
            if let issue = resolution.issue {
                throw ProcessRunnerError.invalidResponse(issue.message)
            }

            let status: ClaudeAuthStatus
            do {
                status = try await apiClient.fetchStatus()
            } catch {
                throw ProcessRunnerError.invalidResponse(Self.credentialsNotFoundMessage)
            }

            if status.loggedIn == true {
                throw ProcessRunnerError.invalidResponse(Self.loggedInWithoutCredentialsMessage)
            }

            throw ProcessRunnerError.invalidResponse(Self.credentialsNotFoundMessage)
        }

        if credentialLoader.needsRefresh(credentials.oauth), credentials.source != .environment {
            guard Self.hasRefreshToken(credentials) else {
                throw ProcessRunnerError.invalidResponse(Self.sessionExpiredMessage)
            }

            credentials = try await apiClient.refreshToken(credentials, credentialLoader)
        }

        return credentials
    }

    func refreshCredentialsAfterAuthFailure(_ credentials: ClaudeCredentialResult) async throws -> ClaudeCredentialResult {
        guard credentials.source != .environment, Self.hasRefreshToken(credentials) else {
            throw ProcessRunnerError.invalidResponse(Self.authenticationFailedMessage)
        }
        return try await apiClient.refreshToken(credentials, credentialLoader)
    }

    func parseISODate(_ isoString: String?) -> Date? {
        guard let isoString else {
            return nil
        }

        let fractionalFormatter = ISO8601DateFormatter()
        fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractionalFormatter.date(from: isoString) {
            return date
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: isoString)
    }

    func detailText(from credentials: ClaudeCredentialResult, accountInfo: ClaudeAccountInfo?) -> String? {
        let tier = credentials.oauth.subscriptionType.map(formatSubscriptionType)
        let identity = accountInfo.flatMap {
            $0.displayName ?? $0.email ?? $0.organizationName
        }

        var components: [String] = []
        if let tier {
            components.append(tier)
        }
        if let identity {
            components.append(identity)
        }

        return components.isEmpty ? nil : components.joined(separator: " · ")
    }

    func formatSubscriptionType(_ raw: String) -> String {
        switch raw.lowercased() {
        case "claude_max", "max":
            return "Max"
        case "claude_pro", "pro":
            return "Pro"
        case "api", "claude_api":
            return "API"
        default:
            return raw
        }
    }

    func shouldRetryAfterAuthenticationError(_ error: ProcessRunnerError) -> Bool {
        guard case let .invalidResponse(message) = error else {
            return false
        }

        return message == Self.authenticationFailedMessage
    }

    static func liveFetchStatus() async throws -> ClaudeAuthStatus {
        let output = try await ProcessRunner.run(
            executable: "claude",
            arguments: ["auth", "status", "--json"],
            timeout: 10
        )

        return try JSONDecoder().decode(ClaudeAuthStatus.self, from: Data(output.utf8))
    }

    static func liveRefreshToken(
        _ credentials: ClaudeCredentialResult,
        credentialLoader: ClaudeCredentialLoader
    ) async throws -> ClaudeCredentialResult {
        guard let refreshToken = credentials.oauth.refreshToken?.trimmingCharacters(in: .whitespacesAndNewlines),
              !refreshToken.isEmpty else {
            return credentials
        }

        guard let url = URL(string: "https://platform.claude.com/v1/oauth/token") else {
            throw ProcessRunnerError.invalidResponse("Claude token refresh failed: Invalid URL.")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: String] = [
            "grant_type": "refresh_token",
            "refresh_token": refreshToken,
            "client_id": oauthClientID,
            "scope": refreshScope(for: credentials)
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ProcessRunnerError.invalidResponse("Claude token refresh failed: Invalid response.")
        }

        switch httpResponse.statusCode {
        case 400, 401:
            throw ProcessRunnerError.invalidResponse(Self.sessionExpiredMessage)
        case 200..<300:
            break
        default:
            throw ProcessRunnerError.invalidResponse(
                "Claude token refresh failed with HTTP \(httpResponse.statusCode)."
            )
        }

        let refreshResponse = try JSONDecoder().decode(ClaudeRefreshResponse.self, from: data)
        guard let accessToken = refreshResponse.accessToken?.trimmingCharacters(in: .whitespacesAndNewlines),
              !accessToken.isEmpty else {
            throw ProcessRunnerError.invalidResponse("Claude token refresh returned no access token.")
        }

        var updated = credentials
        updated.oauth.accessToken = accessToken

        if let returnedRefreshToken = refreshResponse.refreshToken?.trimmingCharacters(in: .whitespacesAndNewlines),
           !returnedRefreshToken.isEmpty {
            updated.oauth.refreshToken = returnedRefreshToken
        }

        if let expiresIn = refreshResponse.expiresIn {
            updated.oauth.expiresAt = Date().timeIntervalSince1970 * 1000 + Double(expiresIn) * 1000
        }

        if let grantedScopes = refreshResponse.grantedScopes, !grantedScopes.isEmpty {
            updated.oauth.scopes = grantedScopes
        }

        credentialLoader.saveCredentials(updated)
        return updated
    }

    static func liveFetchUsage(with accessToken: String) async throws -> ClaudeUsageResponse {
        guard let url = URL(string: "https://api.anthropic.com/api/oauth/usage?cedar_ember=1&skip_spend=1") else {
            throw ProcessRunnerError.invalidResponse("Claude usage request failed: Invalid URL.")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        request.setValue(
            "Bearer \(accessToken.trimmingCharacters(in: .whitespacesAndNewlines))",
            forHTTPHeaderField: "Authorization"
        )
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")
        request.setValue("TokenWatch", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw ProcessRunnerError.invalidResponse(
                "Claude usage request failed: \(error.localizedDescription)"
            )
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ProcessRunnerError.invalidResponse("Claude usage request failed: Invalid response.")
        }

        switch httpResponse.statusCode {
        case 200..<300:
            return try JSONDecoder().decode(ClaudeUsageResponse.self, from: data)
        case 401, 403:
            throw ProcessRunnerError.invalidResponse(Self.authenticationFailedMessage)
        default:
            throw ProcessRunnerError.invalidResponse(
                "Claude usage endpoint returned HTTP \(httpResponse.statusCode)."
            )
        }
    }

    /// The scopes the Claude CLI itself requests. Used only when the stored
    /// credentials do not record what they were granted.
    static let defaultOAuthScopes = [
        "user:profile",
        "user:inference",
        "user:sessions:claude_code",
        "user:mcp_servers"
    ]

    static let oauthClientID = "9d1c250a-e61b-44d9-88ed-5944d1962f5e"

    /// Replay the grant's own scopes on refresh. Sending a narrower fixed list
    /// down-scopes the rotated token, which is then written back to the shared
    /// credential store and quietly strips capabilities from the Claude CLI.
    static func refreshScope(for credentials: ClaudeCredentialResult) -> String {
        let scopes = credentials.oauth.scopes ?? []
        return (scopes.isEmpty ? defaultOAuthScopes : scopes).joined(separator: " ")
    }

    private static let credentialsNotFoundMessage = "Claude credentials not found."
    private static let loggedInWithoutCredentialsMessage = "Claude is logged in, but credentials could not be read from file, Keychain, or environment."
    private static let sessionExpiredMessage = "Claude session expired; log in again."
    private static let authenticationFailedMessage = "Claude authentication failed."

    private static func hasRefreshToken(_ credentials: ClaudeCredentialResult) -> Bool {
        guard let refreshToken = credentials.oauth.refreshToken else {
            return false
        }

        return !refreshToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func makeSnapshot(
        from response: ClaudeUsageResponse,
        credentials: ClaudeCredentialResult,
        accountInfo: ClaudeAccountInfo?
    ) -> ProviderSnapshot {
        let fiveHour: UsageWindow
        if let quota = response.fiveHour {
            fiveHour = UsageWindow(
                kind: .fiveHour,
                usedPercentage: quota.utilization,
                resetsAt: parseISODate(quota.resetsAt),
                message: nil
            )
        } else {
            fiveHour = UsageWindow(
                kind: .fiveHour,
                usedPercentage: nil,
                resetsAt: nil,
                message: "No 5h limit returned."
            )
        }

        let weekly: UsageWindow
        if let quota = response.sevenDay {
            weekly = UsageWindow(
                kind: .weekly,
                usedPercentage: quota.utilization,
                resetsAt: parseISODate(quota.resetsAt),
                message: nil
            )
        } else {
            weekly = UsageWindow(
                kind: .weekly,
                usedPercentage: nil,
                resetsAt: nil,
                message: "No weekly limit returned."
            )
        }

        let modelWindows = response.modelScopedLimits.map { limit in
            ModelUsageWindow(
                modelName: limit.modelName,
                window: UsageWindow(
                    kind: .modelWeekly,
                    usedPercentage: limit.percent,
                    resetsAt: parseISODate(limit.resetsAt),
                    message: nil
                ),
                isActive: limit.isActive
            )
        }

        return ProviderSnapshot(
            provider: .claude,
            fiveHour: fiveHour,
            weekly: weekly,
            modelWindows: modelWindows,
            detail: detailText(from: credentials, accountInfo: accountInfo),
            bankedResets: response.cedarEmber?.bankedResets() ?? []
        )
    }

    private func errorSnapshot(for error: Error) -> ProviderSnapshot {
        let message = error.localizedDescription
        return ProviderSnapshot(
            provider: .claude,
            fiveHour: UsageWindow(
                kind: .fiveHour,
                usedPercentage: nil,
                resetsAt: nil,
                message: message
            ),
            weekly: UsageWindow(
                kind: .weekly,
                usedPercentage: nil,
                resetsAt: nil,
                message: message
            ),
            modelWindows: [],
            detail: nil
        )
    }
}

struct ClaudeAuthStatus: Decodable, Sendable {
    let loggedIn: Bool?
}

struct ClaudeUsageResponse: Decodable, Sendable {
    let fiveHour: ClaudeQuotaData?
    let sevenDay: ClaudeQuotaData?
    let limits: [ClaudeLimit]
    var cedarEmber: ClaudeCedarEmber? = nil

    init(fiveHour: ClaudeQuotaData?, sevenDay: ClaudeQuotaData?, limits: [ClaudeLimit] = []) {
        self.fiveHour = fiveHour
        self.sevenDay = sevenDay
        self.limits = limits
    }

    var modelScopedLimits: [ClaudeLimit] {
        let candidates = limits.enumerated().compactMap { index, limit -> (Int, ClaudeLimit)? in
            guard limit.kind == "weekly_scoped",
                  limit.percent != nil,
                  !limit.modelName.isEmpty else {
                return nil
            }

            return (index, limit)
        }

        return candidates
            .sorted { lhs, rhs in
                let lhsLimit = lhs.1
                let rhsLimit = rhs.1
                let lhsIsFable = lhsLimit.modelName.lowercased().contains("fable")
                let rhsIsFable = rhsLimit.modelName.lowercased().contains("fable")

                if lhsIsFable != rhsIsFable {
                    return lhsIsFable
                }

                if lhsLimit.isActive != rhsLimit.isActive {
                    return lhsLimit.isActive
                }

                if lhsLimit.percent != rhsLimit.percent {
                    return (lhsLimit.percent ?? 0) > (rhsLimit.percent ?? 0)
                }

                return lhs.0 < rhs.0
            }
            .map(\.1)
    }

    private enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
        case limits
        case cedarEmber = "cedar_ember"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        fiveHour = try container.decodeIfPresent(ClaudeQuotaData.self, forKey: .fiveHour)
        sevenDay = try container.decodeIfPresent(ClaudeQuotaData.self, forKey: .sevenDay)
        limits = (try? container.decode([ClaudeLimit].self, forKey: .limits)) ?? []
        cedarEmber = try? container.decode(ClaudeCedarEmber.self, forKey: .cedarEmber)
    }
}

struct ClaudeQuotaData: Decodable, Sendable {
    let utilization: Double?
    let resetsAt: String?

    private enum CodingKeys: String, CodingKey {
        case utilization
        case resetsAt = "resets_at"
    }
}

struct ClaudeLimit: Decodable, Sendable {
    let kind: String
    let percent: Double?
    let resetsAt: String?
    let scope: ClaudeLimitScope?
    let isActive: Bool

    init(kind: String, percent: Double?, resetsAt: String?, modelName: String?, isActive: Bool) {
        self.kind = kind
        self.percent = percent
        self.resetsAt = resetsAt
        self.scope = modelName.map {
            ClaudeLimitScope(model: ClaudeLimitModel(displayName: $0))
        }
        self.isActive = isActive
    }

    var modelName: String {
        scope?.model?.displayName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private enum CodingKeys: String, CodingKey {
        case kind
        case percent
        case resetsAt = "resets_at"
        case scope
        case isActive = "is_active"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        kind = try container.decodeIfPresent(String.self, forKey: .kind) ?? ""
        percent = try container.decodeIfPresent(Double.self, forKey: .percent)
        resetsAt = try container.decodeIfPresent(String.self, forKey: .resetsAt)
        scope = try container.decodeIfPresent(ClaudeLimitScope.self, forKey: .scope)
        isActive = try container.decodeIfPresent(Bool.self, forKey: .isActive) ?? false
    }
}

struct ClaudeLimitScope: Decodable, Sendable {
    let model: ClaudeLimitModel?
}

struct ClaudeLimitModel: Decodable, Sendable {
    let displayName: String?

    private enum CodingKeys: String, CodingKey {
        case displayName = "display_name"
    }
}

struct ClaudeRefreshResponse: Decodable, Sendable {
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let scope: String?

    /// The echoed `scope` split into individual scopes, or nil when absent.
    var grantedScopes: [String]? {
        guard let scope else { return nil }
        let parts = scope.split(whereSeparator: \.isWhitespace).map(String.init)
        return parts.isEmpty ? nil : parts
    }

    private enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case scope
    }
}

struct ClaudeRefreshErrorResponse: Decodable, Sendable {
    let error: String?
}

struct ClaudeCedarEmber: Decodable, Sendable {
    let eligible: Bool
    let ineligibleReason: String?
    let cooldownUntil: String?
    let grants: [LossyGrant]

    enum CodingKeys: String, CodingKey {
        case eligible, grants
        case ineligibleReason = "ineligible_reason", cooldownUntil = "cooldown_until"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        eligible = try container.decode(Bool.self, forKey: .eligible)
        ineligibleReason = try? container.decode(String.self, forKey: .ineligibleReason)
        cooldownUntil = try? container.decode(String.self, forKey: .cooldownUntil)
        grants = (try? container.decode([LossyGrant].self, forKey: .grants)) ?? []
    }

    struct LossyGrant: Decodable, Sendable {
        let value: Grant?
        init(from decoder: Decoder) throws { value = try? Grant(from: decoder) }
    }

    struct Grant: Decodable, Sendable {
        let id: String
        let label: String
        let resetsLeft: Int
        let startsAt: String?
        let endsAt: String?
        let clears: [String]
        let paused: Bool
        let usableNow: Bool
        let useRequiresLimit: Bool
        let givesBackWeekly: Bool
        let type: String?
        let unavailableReason: String?

        struct LossyString: Decodable, Sendable {
            let value: String?
            init(from decoder: Decoder) throws { value = try? String(from: decoder) }
        }

        enum CodingKeys: String, CodingKey {
            case id, label, clears, paused
            case resetsLeft = "resets_left", startsAt = "starts_at", endsAt = "ends_at"
            case usableNow = "usable_now", useRequiresLimit = "use_requires_limit"
            case givesBackWeekly = "gives_back_weekly", type
            case unavailableReason = "unavailable_reason"
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            resetsLeft = try container.decode(Int.self, forKey: .resetsLeft)
            label = (try? container.decode(String.self, forKey: .label)) ?? ""
            startsAt = try? container.decode(String.self, forKey: .startsAt)
            endsAt = try? container.decode(String.self, forKey: .endsAt)
            let known = Set(["five_hour", "seven_day", "seven_day_overage_included",
                "seven_day_opus", "seven_day_sonnet", "seven_day_cowork",
                "seven_day_omelette", "seven_day_oauth_apps"])
            clears = ((try? container.decode([LossyString].self, forKey: .clears)) ?? [])
                .compactMap(\.value).filter { known.contains($0) }
            paused = (try? container.decode(Bool.self, forKey: .paused)) ?? false
            usableNow = (try? container.decode(Bool.self, forKey: .usableNow)) ?? false
            useRequiresLimit = (try? container.decode(Bool.self, forKey: .useRequiresLimit)) ?? true
            givesBackWeekly = (try? container.decode(Bool.self, forKey: .givesBackWeekly)) ?? false
            let rawType = try? container.decode(String.self, forKey: .type)
            type = ["session", "weekly", "full"].contains(rawType ?? "") ? rawType : nil
            unavailableReason = try? container.decode(String.self, forKey: .unavailableReason)
        }
    }

    func bankedResets(now: Date = .now) -> [BankedReset] {
        let parse = { (s: String?) in ClaudeProbe().parseISODate(s) }
        let cooldown = parse(cooldownUntil).map { $0 > now } ?? false
        return grants.compactMap { item in
            guard let g = item.value, BankedReset.validID(g.id), g.resetsLeft >= 0 else { return nil }
            let expiry = parse(g.endsAt)
            let expired = expiry.map { $0 <= now } ?? false
            let usable = eligible && g.usableNow && !g.paused && !expired && !cooldown && g.resetsLeft > 0
            let status = expired ? "expired" : g.resetsLeft == 0 ? "redeemed" : g.paused ? "paused" : usable ? "available" : "unavailable"
            let clearSet = Set(g.clears)
            let kind: String
            if g.givesBackWeekly {
                kind = "fable"
            } else if let type = g.type {
                kind = type
            } else if clearSet == ["five_hour"] {
                kind = "session"
            } else if !clearSet.isEmpty && !clearSet.contains("five_hour") {
                kind = "weekly"
            } else {
                kind = "full"
            }
            var note: String?
            if !usable && !expired && g.resetsLeft > 0 {
                if !eligible && ineligibleReason == "surface" {
                    note = "Claude only allows this reset on claude.ai or Claude Desktop."
                } else if !eligible {
                    note = "Claude reports this reset is unavailable (\(ineligibleReason ?? "ineligible"))."
                } else if cooldown {
                    note = "Claude allows another reset after \(parse(cooldownUntil)!.ISO8601Format())."
                } else if let reason = g.unavailableReason {
                    switch reason {
                    case "cooldown": note = "Claude allows another reset shortly."
                    case "blocked_five_hour": note = "Can't be used while you're at your 5h limit."
                    case "blocked_seven_day": note = "Can't be used while you're at your weekly limit."
                    case "blocked_opus": note = "Can't be used while you're at your Opus weekly limit."
                    case "blocked_sonnet": note = "Can't be used while you're at your Sonnet weekly limit."
                    case "blocked_other": note = "Can't be used while you're at another limit it doesn't refill."
                    case "cannot_clear": note = "Doesn't refill the limit you've reached."
                    case "needs_limit": note = "Usable once you reach a limit it refills."
                    default: note = "Claude reports this reset is unavailable right now."
                    }
                } else if !g.usableNow && g.useRequiresLimit {
                    note = "Claude allows this reset once you reach a limit."
                }
            }
            let names = ["five_hour": "5h", "seven_day": "weekly", "seven_day_overage_included": "Fable weekly",
                "seven_day_opus": "Opus weekly", "seven_day_sonnet": "Sonnet weekly"]
            let clears = g.clears.compactMap { names[$0] }
            let title = ["session": "5-hour reset", "weekly": "Weekly reset", "full": "Full reset", "fable": "Fable reset"][kind]!
            let label = g.label.trimmingCharacters(in: .whitespacesAndNewlines)
            let detail = kind == "fable" ? "Returns what Fable used to your weekly limit" :
                clears.isEmpty ? nil : "Refills " + clears.joined(separator: " and ") + " limits"
            return BankedReset(id: g.id, title: label.isEmpty ? title : label,
                detail: detail, grantedAt: parse(g.startsAt), expiresAt: expiry,
                status: status, usable: usable, remaining: g.resetsLeft, note: note, kind: kind)
        }
    }
}

protocol ClaudeResetTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, Int)
}

struct ClaudeLiveResetTransport: ClaudeResetTransport {
    func send(_ request: URLRequest) async throws -> (Data, Int) {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ProcessRunnerError.invalidResponse("Invalid response.")
        }
        return (data, http.statusCode)
    }
}

struct ClaudeBankedResetApplier: BankedResetApplying {
    let probe: ClaudeProbe
    let transport: any ClaudeResetTransport

    func apply(id: String, idempotencyKey: String) async -> BankedResetUpstreamResult {
        guard BankedReset.validID(id), idempotencyKey.count <= 64, BankedReset.validID(idempotencyKey) else {
            return .init(outcome: .error, detail: "Invalid reset identifier or request key.")
        }
        do {
            var credentials = try await probe.loadCredentials()
            for attempt in 0...1 {
                let result = await attemptReset(token: credentials.oauth.accessToken, id: id, key: idempotencyKey)
                if result.authenticationFailed && attempt == 0 {
                    do { credentials = try await probe.refreshCredentialsAfterAuthFailure(credentials) }
                    catch { return .init(outcome: .error, detail: "Claude authentication failed.") }
                    continue
                }
                return result.result
            }
        } catch {
            return .init(outcome: .error, detail: error.localizedDescription)
        }
        return .init(outcome: .error, detail: "Claude authentication failed.")
    }

    private func attemptReset(token: String, id: String, key: String) async -> (result: BankedResetUpstreamResult, authenticationFailed: Bool) {
        var sent = false
        do {
            func request(_ path: String, method: String = "GET") -> URLRequest {
                var r = URLRequest(url: URL(string: "https://api.anthropic.com" + path)!)
                r.httpMethod = method
                r.timeoutInterval = 30
                r.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
                r.setValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")
                r.setValue("application/json", forHTTPHeaderField: "Content-Type")
                r.setValue("application/json", forHTTPHeaderField: "Accept")
                return r
            }
            let (profile, profileStatus) = try await transport.send(request("/api/oauth/profile"))
            guard (200..<300).contains(profileStatus) else { return Self.httpFailure(profileStatus) }
            let json = try JSONSerialization.jsonObject(with: profile) as? [String: Any]
            guard let org = (json?["organization"] as? [String: Any])?["uuid"] as? String, BankedReset.validID(org) else {
                return (.init(outcome: .error, detail: "Invalid organization identifier."), false)
            }
            var post = request("/api/organizations/\(org)/reset_rate_limits", method: "POST")
            post.httpBody = try JSONSerialization.data(withJSONObject: ["program": "cedar_ember", "grant_id": id, "request_id": key])
            sent = true
            let (data, status) = try await transport.send(post)
            guard (200..<300).contains(status) else { return Self.httpFailure(status) }
            let response = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let outcome: BankedResetOutcome
            switch response?["result"] as? String {
            case "reset": outcome = .reset
            case "already_used": outcome = .alreadyRedeemed
            case "not_limited": outcome = .nothingToReset
            case "cooldown": outcome = .cooldown
            case "ineligible": outcome = .ineligible
            default: outcome = .unavailable
            }
            return (.init(outcome: outcome, detail: response?["reason"] as? String), false)
        } catch {
            return (.init(outcome: sent ? .unconfirmed : .error, detail: error.localizedDescription), false)
        }
    }

    private static func httpFailure(_ status: Int) -> (result: BankedResetUpstreamResult, authenticationFailed: Bool) {
        if status == 401 || status == 403 {
            return (.init(outcome: .error, detail: "Claude authentication failed."), true)
        }
        return (.init(outcome: status == 429 ? .rateLimited : .error, detail: "HTTP \(status)."), false)
    }
}
