import Foundation

// MARK: - App Language

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case japanese = "ja"
    case korean = "ko"
    case chineseSimplified = "zh-Hans"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .chineseSimplified: return "简体中文"
        }
    }
}

// MARK: - Localization

struct Loc {
    let lang: AppLanguage

    init(lang: AppLanguage = .english) {
        self.lang = lang
    }

    // MARK: - Properties

    var usage: String {
        switch lang {
        case .english: return "Usage"
        case .spanish: return "Uso"
        case .french: return "Utilisation"
        case .german: return "Nutzung"
        case .japanese: return "使用状況"
        case .korean: return "사용량"
        case .chineseSimplified: return "用量"
        }
    }

    var settings: String {
        switch lang {
        case .english: return "Settings"
        case .spanish: return "Ajustes"
        case .french: return "Réglages"
        case .german: return "Einstellungen"
        case .japanese: return "設定"
        case .korean: return "설정"
        case .chineseSimplified: return "设置"
        }
    }

    var autoRefresh: String {
        switch lang {
        case .english: return "Auto Refresh"
        case .spanish: return "Actualización automática"
        case .french: return "Actualisation automatique"
        case .german: return "Automatisch aktualisieren"
        case .japanese: return "自動更新"
        case .korean: return "자동 새로고침"
        case .chineseSimplified: return "自动刷新"
        }
    }

    var launchAtStartup: String {
        switch lang {
        case .english: return "Launch at Startup"
        case .spanish: return "Iniciar al arrancar"
        case .french: return "Lancer au démarrage"
        case .german: return "Beim Start starten"
        case .japanese: return "ログイン時に起動"
        case .korean: return "시작 시 실행"
        case .chineseSimplified: return "开机自启动"
        }
    }

    var claudeShowsFable: String {
        switch lang {
        case .english: return "Show Fable for Claude"
        case .spanish: return "Mostrar Fable para Claude"
        case .french: return "Afficher Fable pour Claude"
        case .german: return "Fable für Claude anzeigen"
        case .japanese: return "ClaudeにFableを表示"
        case .korean: return "Claude에 Fable 표시"
        case .chineseSimplified: return "为 Claude 显示 Fable"
        }
    }

    var claudeShowsFableDesc: String {
        switch lang {
        case .english: return "With \"7d only\" on, show Claude's Fable usage in the menu bar instead of its weekly usage."
        case .spanish: return "Con \"Solo 7d\" activado, muestra en la barra de menú el uso de Fable de Claude en lugar del uso semanal."
        case .french: return "Avec « 7j seulement » activé, afficher dans la barre des menus l'utilisation de Fable au lieu de l'utilisation hebdomadaire de Claude."
        case .german: return "Wenn „Nur 7 T.“ aktiv ist, in der Menüleiste die Fable-Nutzung statt der wöchentlichen Nutzung von Claude anzeigen."
        case .japanese: return "「7日のみ」がオンのとき、メニューバーにClaudeの週間使用量の代わりにFableの使用量を表示します。"
        case .korean: return "\"7일만\"이 켜져 있으면 메뉴 바에 Claude의 주간 사용량 대신 Fable 사용량을 표시합니다."
        case .chineseSimplified: return "启用“仅 7 天”时，菜单栏显示 Claude 的 Fable 用量，而非每周用量。"
        }
    }

    var geminiOtherModels: String {
        switch lang {
        case .english: return "Other Gemini Models"
        case .spanish: return "Otros modelos de Gemini"
        case .french: return "Autres modèles Gemini"
        case .german: return "Andere Gemini-Modelle"
        case .japanese: return "その他のGeminiモデル"
        case .korean: return "기타 Gemini 모델"
        case .chineseSimplified: return "其他 Gemini 模型"
        }
    }

    var geminiOtherModelsDesc: String {
        switch lang {
        case .english: return "Show Gemini's Claude and GPT model quotas alongside the Gemini models."
        case .spanish: return "Muestra las cuotas de los modelos Claude y GPT de Gemini junto a los modelos de Gemini."
        case .french: return "Afficher les quotas des modèles Claude et GPT de Gemini aux côtés des modèles Gemini."
        case .german: return "Kontingente für Gemini Claude- und GPT-Modelle neben den Gemini-Modellen anzeigen."
        case .japanese: return "Geminiモデルと並んで、GeminiのClaudeおよびGPTモデルの使用制限を表示します。"
        case .korean: return "Gemini 모델과 함께 Gemini의 Claude 및 GPT 모델 할당량을 표시합니다."
        case .chineseSimplified: return "在 Gemini 模型旁显示 Gemini 的 Claude 和 GPT 模型配额。"
        }
    }

    var menuBarAgentsDesc: String {
        switch lang {
        case .english: return "Ticked agents appear in the menu bar. \"7d only\" shrinks an agent's pill to its long-window percentage."
        case .spanish: return "Los agentes marcados aparecen en la barra de menú. \"Solo 7d\" reduce la burbuja al porcentaje de la ventana larga."
        case .french: return "Les agents cochés apparaissent dans la barre des menus. « 7j seulement » réduit la pastille au pourcentage de la fenêtre longue."
        case .german: return "Aktivierte Agenten werden in der Menüleiste angezeigt. „Nur 7 T.“ reduziert die Kapsel auf den Prozentwert des langen Fensters."
        case .japanese: return "チェックを入れたエージェントがメニューバーに表示されます。「7日のみ」は長期ウィンドウの割合だけを表示します。"
        case .korean: return "선택된 에이전트가 메뉴 바에 표시됩니다. \"7일만\"은 장기 기간의 백분율만 표시합니다."
        case .chineseSimplified: return "勾选的 Agent 将显示在菜单栏中。“仅 7 天”仅显示长周期的百分比。"
        }
    }

    var longWindowOnly: String {
        switch lang {
        case .english: return "7d only"
        case .spanish: return "Solo 7d"
        case .french: return "7j seulement"
        case .german: return "Nur 7 T."
        case .japanese: return "7日のみ"
        case .korean: return "7일만"
        case .chineseSimplified: return "仅 7 天"
        }
    }

    var longWindowOnlyDesc: String {
        switch lang {
        case .english: return "Show only the weekly (or monthly) percentage in the menu bar."
        case .spanish: return "Muestra solo el porcentaje semanal (o mensual) en la barra de menú."
        case .french: return "N'afficher que le pourcentage hebdomadaire (ou mensuel) dans la barre des menus."
        case .german: return "Nur den wöchentlichen (oder monatlichen) Prozentwert in der Menüleiste anzeigen."
        case .japanese: return "メニューバーに週間（または月間）の割合のみを表示します。"
        case .korean: return "메뉴 바에 주간(또는 월간) 백분율만 표시합니다."
        case .chineseSimplified: return "菜单栏中仅显示每周（或每月）百分比。"
        }
    }

    var usageAPI: String {
        switch lang {
        case .english: return "Local API"
        case .spanish: return "API local"
        case .french: return "API locale"
        case .german: return "Lokale API"
        case .japanese: return "ローカルAPI"
        case .korean: return "로컬 API"
        case .chineseSimplified: return "本地 API"
        }
    }

    var usageAPIEnable: String {
        switch lang {
        case .english: return "Serve usage over HTTP"
        case .spanish: return "Servir el uso por HTTP"
        case .french: return "Servir l'utilisation via HTTP"
        case .german: return "Nutzung über HTTP bereitstellen"
        case .japanese: return "HTTPで使用状況を提供"
        case .korean: return "HTTP로 사용량 제공"
        case .chineseSimplified: return "通过 HTTP 提供用量"
        }
    }

    var usageAPIPort: String {
        switch lang {
        case .english: return "Port"
        case .spanish: return "Puerto"
        case .french: return "Port"
        case .german: return "Port"
        case .japanese: return "ポート"
        case .korean: return "포트"
        case .chineseSimplified: return "端口"
        }
    }

    var usageAPIDesc: String {
        switch lang {
        case .english: return "Serves the current usage as JSON on this Mac only (127.0.0.1): GET /usage for every provider, /usage/<provider> for one, and /health."
        case .spanish: return "Sirve el uso actual como JSON solo en este Mac (127.0.0.1): GET /usage para todos los proveedores, /usage/<proveedor> para uno y /health."
        case .french: return "Fournit l'utilisation actuelle en JSON sur ce Mac uniquement (127.0.0.1) : GET /usage pour tous les fournisseurs, /usage/<fournisseur> pour un seul, et /health."
        case .german: return "Stellt die aktuelle Nutzung als JSON nur auf diesem Mac bereit (127.0.0.1): GET /usage für alle Anbieter, /usage/<anbieter> für einen und /health."
        case .japanese: return "このMac上のみ（127.0.0.1）で現在の使用状況をJSONとして提供します。GET /usage で全プロバイダー、/usage/<provider> で個別、/health。"
        case .korean: return "이 Mac에서만(127.0.0.1) 현재 사용량을 JSON으로 제공합니다. GET /usage는 모든 제공자, /usage/<provider>는 하나, /health."
        case .chineseSimplified: return "仅在本机（127.0.0.1）以 JSON 提供当前用量：GET /usage 获取所有提供商，/usage/<provider> 获取单个，/health。"
        }
    }

    var usageAPIListening: String {
        switch lang {
        case .english: return "Listening at"
        case .spanish: return "Escuchando en"
        case .french: return "À l'écoute sur"
        case .german: return "Lauscht auf"
        case .japanese: return "待ち受け中:"
        case .korean: return "수신 대기 중:"
        case .chineseSimplified: return "正在监听"
        }
    }

    var usageAPIFailed: String {
        switch lang {
        case .english: return "Could not start:"
        case .spanish: return "No se pudo iniciar:"
        case .french: return "Impossible de démarrer :"
        case .german: return "Start fehlgeschlagen:"
        case .japanese: return "起動できません:"
        case .korean: return "시작할 수 없음:"
        case .chineseSimplified: return "无法启动："
        }
    }

    var usageAPIStopped: String {
        switch lang {
        case .english: return "Stopped."
        case .spanish: return "Detenido."
        case .french: return "Arrêté."
        case .german: return "Gestoppt."
        case .japanese: return "停止中。"
        case .korean: return "중지됨."
        case .chineseSimplified: return "已停止。"
        }
    }

    var paceReveal: String {
        switch lang {
        case .english: return "Reveal by Pace"
        case .spanish: return "Mostrar según el ritmo"
        case .french: return "Afficher selon le rythme"
        case .german: return "Nach Tempo einblenden"
        case .japanese: return "ペースに応じて表示"
        case .korean: return "페이스별 표시"
        case .chineseSimplified: return "按节奏显示"
        }
    }

    var paceRevealDesc: String {
        switch lang {
        case .english: return "Show unticked agents in the menu bar while their pace is above or below these percentages."
        case .spanish: return "Muestra los agentes no marcados en la barra de menú mientras su ritmo esté por encima o por debajo de estos porcentajes."
        case .french: return "Afficher les agents non cochés dans la barre des menus lorsque leur rythme est supérieur ou inférieur à ces pourcentages."
        case .german: return "Deaktivierte Agenten in der Menüleiste anzeigen, wenn ihr Tempo über oder unter diesen Prozentwerten liegt."
        case .japanese: return "チェックが外れているエージェントのペースが設定割合を上回るか下回った場合にメニューバーに表示します。"
        case .korean: return "선택 해제된 에이전트의 페이스가 이 비율보다 높거나 낮을 때 메뉴 바에 표시합니다."
        case .chineseSimplified: return "当未勾选 Agent 的节奏高于或低于这些百分比时，在菜单栏中显示。"
        }
    }

    var enabled: String {
        switch lang {
        case .english: return "Enabled"
        case .spanish: return "Activado"
        case .french: return "Activé"
        case .german: return "Aktiviert"
        case .japanese: return "有効"
        case .korean: return "활성화됨"
        case .chineseSimplified: return "已启用"
        }
    }

    var paceAbove: String {
        switch lang {
        case .english: return "Above"
        case .spanish: return "Por encima"
        case .french: return "Au-dessus"
        case .german: return "Über"
        case .japanese: return "上限超過"
        case .korean: return "이상"
        case .chineseSimplified: return "高于"
        }
    }

    var paceBelow: String {
        switch lang {
        case .english: return "Below"
        case .spanish: return "Por debajo"
        case .french: return "En dessous"
        case .german: return "Unter"
        case .japanese: return "下限未満"
        case .korean: return "이하"
        case .chineseSimplified: return "低于"
        }
    }

    var resetReveal: String {
        switch lang {
        case .english: return "Reveal on Reset"
        case .spanish: return "Mostrar al reiniciar"
        case .french: return "Afficher lors de la réinitialisation"
        case .german: return "Bei Zurücksetzung einblenden"
        case .japanese: return "リセット時に表示"
        case .korean: return "초기화 시 표시"
        case .chineseSimplified: return "重置时显示"
        }
    }

    var resetRevealDesc: String {
        switch lang {
        case .english: return "Show unticked agents in the menu bar while their weekly or monthly usage is below this percentage."
        case .spanish: return "Muestra los agentes no marcados en la barra de menú mientras su uso semanal o mensual esté por debajo de este porcentaje."
        case .french: return "Afficher les agents non cochés dans la barre des menus lorsque leur utilisation hebdomadaire ou mensuelle est inférieure à ce pourcentage."
        case .german: return "Deaktivierte Agenten in der Menüleiste anzeigen, wenn ihre wöchentliche oder monatliche Nutzung unter diesem Prozentwert liegt."
        case .japanese: return "チェックが外れているエージェントの週次または月次使用率が指定割合を下回った場合にメニューバーに表示します。"
        case .korean: return "선택 해제된 에이전트의 주간 또는 월간 사용량이 이 비율 미만일 때 메뉴 바에 표시합니다."
        case .chineseSimplified: return "当未勾选 Agent 的周度或月度用量低于此百分比时，在菜单栏中显示。"
        }
    }

    var nearingResetReveal: String {
        switch lang {
        case .english: return "Reveal near Reset"
        case .spanish: return "Mostrar cerca del reinicio"
        case .french: return "Afficher avant la réinitialisation"
        case .german: return "Kurz vor Zurücksetzung einblenden"
        case .japanese: return "リセット直前に表示"
        case .korean: return "초기화 임박 시 표시"
        case .chineseSimplified: return "临近重置时显示"
        }
    }

    var nearingResetRevealDesc: String {
        switch lang {
        case .english: return "Show unticked agents in the menu bar when their weekly or monthly reset is less than this many hours away."
        case .spanish: return "Muestra los agentes no marcados en la barra de menú cuando falten menos de estas horas para su reinicio semanal o mensual."
        case .french: return "Afficher les agents non cochés dans la barre des menus lorsque leur réinitialisation hebdomadaire ou mensuelle a lieu dans moins de ce nombre d'heures."
        case .german: return "Deaktivierte Agenten in der Menüleiste anzeigen, wenn ihre wöchentliche oder monatliche Zurücksetzung weniger als diese Anzahl an Stunden entfernt ist."
        case .japanese: return "チェックが外れているエージェントの週次または月次リセットまで指定時間を切った場合にメニューバーに表示します。"
        case .korean: return "선택 해제된 에이전트의 주간 또는 월간 초기화까지 남은 시간이 지정된 시간 미만일 때 메뉴 바에 표시합니다."
        case .chineseSimplified: return "当未勾选 Agent 的周度或月度重置时间少于指定小时数时，在菜单栏中显示。"
        }
    }

    var usageBelow: String {
        switch lang {
        case .english: return "Usage below"
        case .spanish: return "Uso inferior a"
        case .french: return "Utilisation inférieure à"
        case .german: return "Nutzung unter"
        case .japanese: return "使用率低下"
        case .korean: return "사용량 미만"
        case .chineseSimplified: return "用量低于"
        }
    }

    var withinHours: String {
        switch lang {
        case .english: return "Within"
        case .spanish: return "En menos de"
        case .french: return "Dans les"
        case .german: return "Innerhalb von"
        case .japanese: return "残り時間"
        case .korean: return "남은 시간"
        case .chineseSimplified: return "在指定小时内"
        }
    }

    var general: String {
        switch lang {
        case .english: return "General"
        case .spanish: return "General"
        case .french: return "Général"
        case .german: return "Allgemein"
        case .japanese: return "一般"
        case .korean: return "일반"
        case .chineseSimplified: return "通用"
        }
    }

    var refreshAll: String {
        switch lang {
        case .english: return "Refresh All"
        case .spanish: return "Actualizar todo"
        case .french: return "Tout actualiser"
        case .german: return "Alle aktualisieren"
        case .japanese: return "すべて更新"
        case .korean: return "모두 새로고침"
        case .chineseSimplified: return "刷新全部"
        }
    }

    var providers: String {
        switch lang {
        case .english: return "Providers"
        case .spanish: return "Proveedores"
        case .french: return "Fournisseurs"
        case .german: return "Anbieter"
        case .japanese: return "プロバイダー"
        case .korean: return "제공자"
        case .chineseSimplified: return "服务商"
        }
    }

    var agents: String {
        switch lang {
        case .english: return "Agents"
        case .spanish: return "Agentes"
        case .french: return "Agents"
        case .german: return "Agenten"
        case .japanese: return "エージェント"
        case .korean: return "에이전트"
        case .chineseSimplified: return "Agent"
        }
    }

    var language: String {
        switch lang {
        case .english: return "Language"
        case .spanish: return "Idioma"
        case .french: return "Langue"
        case .german: return "Sprache"
        case .japanese: return "言語"
        case .korean: return "언어"
        case .chineseSimplified: return "语言"
        }
    }

    var openSettings: String {
        switch lang {
        case .english: return "Open Settings"
        case .spanish: return "Abrir Ajustes"
        case .french: return "Ouvrir les Réglages"
        case .german: return "Einstellungen öffnen"
        case .japanese: return "設定を開く"
        case .korean: return "설정 열기"
        case .chineseSimplified: return "打开设置"
        }
    }

    var noAgentsMessage: String {
        switch lang {
        case .english: return "No authenticated agents are available."
        case .spanish: return "No hay agentes autenticados disponibles."
        case .french: return "Aucun agent authentifié n'est disponible."
        case .german: return "Keine authentifizierten Agenten verfügbar."
        case .japanese: return "認証済みのエージェントがありません。"
        case .korean: return "인증된 에이전트를 사용할 수 없습니다."
        case .chineseSimplified: return "没有可用的已认证 Agent。"
        }
    }

    var noAgentsHint: String {
        switch lang {
        case .english: return "Open Settings to see availability and setup instructions."
        case .spanish: return "Abre Ajustes para ver la disponibilidad y las instrucciones de configuración."
        case .french: return "Ouvrez les Réglages pour voir la disponibilité et les instructions de configuration."
        case .german: return "Öffne die Einstellungen, um Verfügbarkeit und Einrichtungsanweisungen zu sehen."
        case .japanese: return "設定を開いて利用可能性とセットアップ手順を確認してください。"
        case .korean: return "설정을 열어 사용 가능 여부와 설정 지침을 확인하세요."
        case .chineseSimplified: return "打开“设置”以查看可用性和设置说明。"
        }
    }

    var autoRefreshDesc: String {
        switch lang {
        case .english: return "Default is 5 minutes. Manual disables background refresh and uses the refresh button only."
        case .spanish: return "El valor predeterminado es 5 minutos. Manual deshabilita la actualización en segundo plano y usa solo el botón de actualización."
        case .french: return "La valeur par défaut est de 5 minutes. Manuel désactive l'actualisation en arrière-plan et utilise uniquement le bouton d'actualisation."
        case .german: return "Standard ist 5 Minuten. Manuell deaktiviert die Hintergrundaktualisierung und verwendet nur die Schaltfläche zum Aktualisieren."
        case .japanese: return "デフォルトは5分です。手動にするとバックグラウンド更新が無効になり、更新ボタンのみ使用されます。"
        case .korean: return "기본값은 5분입니다. 수동은 백그라운드 새로고침을 비활성화하고 새로고침 버튼만 사용합니다."
        case .chineseSimplified: return "默认为 5 分钟。手动模式将禁用后台刷新，仅使用刷新按钮。"
        }
    }

    var launchAtStartupDesc: String {
        switch lang {
        case .english: return "Start Token Watch automatically when you log in to your Mac."
        case .spanish: return "Inicia Token Watch automáticamente al iniciar sesión en tu Mac."
        case .french: return "Lancer Token Watch automatiquement lorsque vous vous connectez à votre Mac."
        case .german: return "Token Watch automatisch starten, wenn du dich auf deinem Mac anmeldest."
        case .japanese: return "MacにログインしたときにToken Watchを自動的に起動します。"
        case .korean: return "Mac에 로그인할 때 Token Watch를 자동으로 시작합니다."
        case .chineseSimplified: return "在登录 Mac 时自动启动 Token Watch。"
        }
    }

    var launchAtStartupApprovalDesc: String {
        switch lang {
        case .english: return "Token Watch is added to Login Items, but macOS still requires approval in System Settings."
        case .spanish: return "Token Watch se añade a los Ítems del inicio de sesión, pero macOS requiere aprobación en los Ajustes del Sistema."
        case .french: return "Token Watch est ajouté aux éléments d'ouverture de session, mais macOS requiert toujours une approbation dans les Réglages Système."
        case .german: return "Token Watch wird zu den Anmeldeobjekten hinzugefügt, macOS erfordert jedoch weiterhin die Genehmigung in den Systemeinstellungen."
        case .japanese: return "Token Watchはログイン項目に追加されますが、macOSのシステム設定での承認が必要です。"
        case .korean: return "Token Watch가 로그인 항목에 추가되지만 macOS 시스템 설정에서 승인이 필요합니다."
        case .chineseSimplified: return "Token Watch 已添加到登录项，但 macOS 仍需要在“系统设置”中予以批准。"
        }
    }

    var launchAtStartupUnsupportedDesc: String {
        switch lang {
        case .english: return "Launch at startup is available only from the packaged app."
        case .spanish: return "Iniciar al arrancar solo está disponible desde la aplicación empaquetada."
        case .french: return "Le lancement au démarrage est disponible uniquement depuis l'application empaquetée."
        case .german: return "Der Start beim Hochfahren ist nur in der verpackten App verfügbar."
        case .japanese: return "ログイン時起動はパッケージ化されたアプリからのみ利用可能です。"
        case .korean: return "시작 시 실행은 패키지된 앱에서만 사용할 수 있습니다."
        case .chineseSimplified: return "开机自启动仅在打包的应用中可用。"
        }
    }

    var providersDesc: String {
        switch lang {
        case .english: return "Codex uses codex app-server. Claude, Gemini, Muse, and Command Code read local CLI credentials; Gemini uses agy's quota service. AliCloud reads the Model Studio console session from Muon."
        case .spanish: return "Codex usa codex app-server. Claude, Gemini, Muse y Command Code leen credenciales locales de la CLI; Gemini usa el servicio de cuotas de agy. AliCloud lee la sesión de la consola Model Studio desde Muon."
        case .french: return "Codex utilise codex app-server. Claude, Gemini, Muse et Command Code lisent les identifiants CLI locaux ; Gemini utilise le service de quota d'agy. AliCloud lit la session de la console Model Studio depuis Muon."
        case .german: return "Codex verwendet codex app-server. Claude, Gemini, Muse und Command Code lesen lokale CLI-Zugangsdaten; Gemini nutzt den Quota-Dienst von agy. AliCloud liest die Model-Studio-Konsolensitzung aus Muon."
        case .japanese: return "Codexはcodex app-serverを使用します。Claude、Gemini、Muse、Command CodeはローカルのCLI資格情報を読み込みます。Geminiはagyのクォータサービスを使用します。AliCloudはMuonのModel Studioコンソールセッションを読み込みます。"
        case .korean: return "Codex는 codex app-server를 사용합니다. Claude, Gemini, Muse 및 Command Code는 로컬 CLI 자격 증명을 읽고, Gemini는 agy의 할당량 서비스를 사용합니다. AliCloud는 Muon의 Model Studio 콘솔 세션을 읽습니다."
        case .chineseSimplified: return "Codex 使用 codex app-server。Claude、Gemini、Muse 和 Command Code 读取本地 CLI 凭据；Gemini 使用 agy 的配额服务。AliCloud 从 Muon 读取 Model Studio 控制台会话。"
        }
    }

    // MARK: - Functions

    func windowLabel(_ kind: UsageWindowKind) -> String {
        switch kind {
        case .fiveHour:
            switch lang {
            case .korean: return "5시간"
            default: return "5h"
            }
        case .weekly:
            switch lang {
            case .english: return "Week"
            case .spanish: return "Semana"
            case .french: return "Semaine"
            case .german: return "Woche"
            case .japanese: return "週"
            case .korean: return "주간"
            case .chineseSimplified: return "周"
            }
        case .modelWeekly:
            switch lang {
            case .english: return "Model week"
            case .spanish: return "Semana del modelo"
            case .french: return "Semaine du modèle"
            case .german: return "Modellwoche"
            case .japanese: return "モデルの週"
            case .korean: return "모델 주간"
            case .chineseSimplified: return "模型周"
            }
        case .monthly:
            switch lang {
            case .english: return "Month"
            case .spanish: return "Mes"
            case .french: return "Mois"
            case .german: return "Monat"
            case .japanese: return "月"
            case .korean: return "월간"
            case .chineseSimplified: return "月"
            }
        }
    }

    func refreshLabel(_ interval: AutoRefreshInterval) -> String {
        if lang == .english {
            return interval.label
        }

        switch interval {
        case .manual:
            switch lang {
            case .spanish: return "Manual"
            case .french: return "Manuel"
            case .german: return "Manuell"
            case .japanese: return "手動"
            case .korean: return "수동"
            case .chineseSimplified: return "手动"
            default: return interval.label
            }
        case .oneMinute:
            switch lang {
            case .spanish: return "1 minuto"
            case .french: return "1 minute"
            case .german: return "1 Minute"
            case .japanese: return "1分"
            case .korean: return "1분"
            case .chineseSimplified: return "1 分钟"
            default: return interval.label
            }
        case .twoMinutes:
            switch lang {
            case .spanish: return "2 minutos"
            case .french: return "2 minutes"
            case .german: return "2 Minuten"
            case .japanese: return "2分"
            case .korean: return "2분"
            case .chineseSimplified: return "2 分钟"
            default: return interval.label
            }
        case .fiveMinutes:
            switch lang {
            case .spanish: return "5 minutos"
            case .french: return "5 minutes"
            case .german: return "5 Minuten"
            case .japanese: return "5分"
            case .korean: return "5분"
            case .chineseSimplified: return "5 分钟"
            default: return interval.label
            }
        case .tenMinutes:
            switch lang {
            case .spanish: return "10 minutos"
            case .french: return "10 minutes"
            case .german: return "10 Minuten"
            case .japanese: return "10分"
            case .korean: return "10분"
            case .chineseSimplified: return "10 分钟"
            default: return interval.label
            }
        case .fifteenMinutes:
            switch lang {
            case .spanish: return "15 minutos"
            case .french: return "15 minutes"
            case .german: return "15 Minuten"
            case .japanese: return "15分"
            case .korean: return "15분"
            case .chineseSimplified: return "15 分钟"
            default: return interval.label
            }
        case .thirtyMinutes:
            switch lang {
            case .spanish: return "30 minutos"
            case .french: return "30 minutes"
            case .german: return "30 Minuten"
            case .japanese: return "30分"
            case .korean: return "30분"
            case .chineseSimplified: return "30 分钟"
            default: return interval.label
            }
        }
    }

    func displayMessage(_ message: String?) -> String {
        guard let message = message else {
            return "—"
        }
        if message == "Loading…" {
            switch lang {
            case .english: return "Loading…"
            case .spanish: return "Cargando…"
            case .french: return "Chargement…"
            case .german: return "Laden…"
            case .japanese: return "読み込み中…"
            case .korean: return "로딩 중…"
            case .chineseSimplified: return "加载中…"
            }
        }
        return message
    }

    func insightMessage(delta: Double) -> String {
        let pct = Int(round(abs(delta)))
        if delta < -5 {
            switch lang {
            case .english: return "\(pct)% over pace"
            case .spanish: return "\(pct)% por encima del ritmo"
            case .french: return "\(pct)% au-dessus du rythme"
            case .german: return "\(pct)% über dem Tempo"
            case .japanese: return "ペース超過 \(pct)%"
            case .korean: return "페이스 초과 \(pct)%"
            case .chineseSimplified: return "超出进度 \(pct)%"
            }
        } else if delta > 5 {
            switch lang {
            case .english: return "\(pct)% to spare"
            case .spanish: return "\(pct)% de margen"
            case .french: return "\(pct)% de marge"
            case .german: return "\(pct)% Reserve"
            case .japanese: return "余裕 \(pct)%"
            case .korean: return "여유 \(pct)%"
            case .chineseSimplified: return "剩余额度 \(pct)%"
            }
        } else {
            switch lang {
            case .english: return "On pace"
            case .spanish: return "Al ritmo"
            case .french: return "Dans le rythme"
            case .german: return "Im Tempo"
            case .japanese: return "順調"
            case .korean: return "페이스 유지"
            case .chineseSimplified: return "符合进度"
            }
        }
    }

    func statusTitle(_ status: AgentStatus) -> String {
        switch status.availability {
        case .loading:
            switch lang {
            case .english: return "Checking…"
            case .spanish: return "Comprobando…"
            case .french: return "Vérification…"
            case .german: return "Prüfen…"
            case .japanese: return "確認中…"
            case .korean: return "확인 중…"
            case .chineseSimplified: return "检查中…"
            }
        case .available:
            switch lang {
            case .english: return "Available"
            case .spanish: return "Disponible"
            case .french: return "Disponible"
            case .german: return "Verfügbar"
            case .japanese: return "利用可能"
            case .korean: return "사용 가능"
            case .chineseSimplified: return "可用"
            }
        case .missingAuth:
            switch lang {
            case .english: return "Auth not found"
            case .spanish: return "Autenticación no encontrada"
            case .french: return "Auth introuvable"
            case .german: return "Auth nicht gefunden"
            case .japanese: return "認証が見つかりません"
            case .korean: return "인증을 찾을 수 없음"
            case .chineseSimplified: return "未找到认证"
            }
        case .accessDenied:
            switch lang {
            case .english: return "Access denied"
            case .spanish: return "Acceso denegado"
            case .french: return "Accès refusé"
            case .german: return "Zugriff verweigert"
            case .japanese: return "アクセスが拒否されました"
            case .korean: return "액세스 거부됨"
            case .chineseSimplified: return "拒绝访问"
            }
        case .sessionExpired:
            switch lang {
            case .english: return "Session expired"
            case .spanish: return "Sesión caducada"
            case .french: return "Session expirée"
            case .german: return "Sitzung abgelaufen"
            case .japanese: return "セッション期限切れ"
            case .korean: return "세션 만료됨"
            case .chineseSimplified: return "会话已过期"
            }
        case .notInstalled:
            switch lang {
            case .english: return "Not installed"
            case .spanish: return "No instalado"
            case .french: return "Non installé"
            case .german: return "Nicht installé" // Wait! french "Non installé" vs German "Nicht installiert"
            case .japanese: return "未インストール"
            case .korean: return "설치되지 않음"
            case .chineseSimplified: return "未安装"
            }
        case .notLoggedIn:
            switch lang {
            case .english: return "Not signed in"
            case .spanish: return "Sesión no iniciada"
            case .french: return "Non connecté"
            case .german: return "Nicht angemeldet"
            case .japanese: return "未サインイン"
            case .korean: return "로그인되지 않음"
            case .chineseSimplified: return "未登录"
            }
        case .error:
            switch lang {
            case .english: return "Error"
            case .spanish: return "Error"
            case .french: return "Erreur"
            case .german: return "Fehler"
            case .japanese: return "エラー"
            case .korean: return "오류"
            case .chineseSimplified: return "错误"
            }
        }
    }

    func statusInstruction(_ status: AgentStatus) -> String? {
        switch (status.provider, status.availability) {
        case (.claude, .missingAuth):
            switch lang {
            case .english: return "Run `claude` in Terminal, then run `/login`."
            case .spanish: return "Ejecuta `claude` en la Terminal y luego ejecuta `/login`."
            case .french: return "Exécutez `claude` dans le Terminal, puis exécutez `/login`."
            case .german: return "Führe `claude` im Terminal aus und führe dann `/login` aus."
            case .japanese: return "ターミナルで `claude` を実行し、次に `/login` を実行してください。"
            case .korean: return "터미널에서 `claude`를 실행한 후 `/login`을 실행하세요."
            case .chineseSimplified: return "在终端中运行 `claude`，然后运行 `/login`。"
            }
        case (.claude, .accessDenied):
            switch lang {
            case .english: return "Allow Keychain access for `Claude Code-credentials`, or run `claude` in Terminal and then `/login`."
            case .spanish: return "Permite el acceso al Llavero para `Claude Code-credentials`, o ejecuta `claude` en la Terminal y luego `/login`."
            case .french: return "Autorisez l'accès au Trousseau pour `Claude Code-credentials`, ou exécutez `claude` dans le Terminal puis `/login`."
            case .german: return "Erlaube den Schlüsselbund-Zugriff für `Claude Code-credentials` oder führe `claude` im Terminal und dann `/login` aus."
            case .japanese: return "`Claude Code-credentials` のキーチェーンアクセスを許可するか、ターミナルで `claude` を実行してから `/login` を実行してください。"
            case .korean: return "`Claude Code-credentials`에 대한 키체인 접근을 허용하거나 터미널에서 `claude`를 실행한 후 `/login`을 실행하세요."
            case .chineseSimplified: return "允许对 `Claude Code-credentials` 的钥匙串访问，或在终端中运行 `claude` 然后运行 `/login`。"
            }
        case (.claude, .sessionExpired):
            switch lang {
            case .english: return "Run `claude` in Terminal, then run `/login` again."
            case .spanish: return "Ejecuta `claude` en la Terminal y luego ejecuta `/login` de nuevo."
            case .french: return "Exécutez `claude` dans le Terminal, puis exécutez à nouveau `/login`."
            case .german: return "Führe `claude` im Terminal aus und führe dann erneut `/login` aus."
            case .japanese: return "ターミナルで `claude` を実行し、再度 `/login` を実行してください。"
            case .korean: return "터미널에서 `claude`를 실행한 후 `/login`을 다시 실행하세요."
            case .chineseSimplified: return "在终端中运行 `claude`，然后再次运行 `/login`。"
            }
        case (.codex, .notInstalled):
            switch lang {
            case .english: return "Install the Codex CLI and make sure `codex` is on PATH."
            case .spanish: return "Instala la CLI de Codex y asegúrate de que `codex` esté en el PATH."
            case .french: return "Installez la CLI Codex et assurez-vous que `codex` est dans le PATH."
            case .german: return "Installiere die Codex-CLI und stelle sicher, dass `codex` im PATH enthalten ist."
            case .japanese: return "Codex CLIをインストールし、`codex` がPATHに含まれていることを確認してください。"
            case .korean: return "Codex CLI를 설치하고 `codex`가 PATH에 있는지 확인하세요."
            case .chineseSimplified: return "安装 Codex CLI 并确保 `codex` 在 PATH 中。"
            }
        case (.codex, .notLoggedIn):
            switch lang {
            case .english: return "Run `codex` in Terminal, then run `/login`."
            case .spanish: return "Ejecuta `codex` en la Terminal y luego ejecuta `/login`."
            case .french: return "Exécutez `codex` dans le Terminal, puis exécutez `/login`."
            case .german: return "Führe `codex` im Terminal aus und führe dann `/login` aus."
            case .japanese: return "ターミナルで `codex` を実行し、次に `/login` を実行してください。"
            case .korean: return "터미널에서 `codex`를 실행한 후 `/login`을 실행하세요."
            case .chineseSimplified: return "在终端中运行 `codex`，然后运行 `/login`。"
            }
        case (.gemini, .missingAuth), (.gemini, .notLoggedIn):
            switch lang {
            case .english: return "Run `agy` in Terminal and sign in, then refresh."
            case .spanish: return "Ejecuta `agy` en la Terminal e inicia sesión, luego actualiza."
            case .french: return "Exécutez `agy` dans le Terminal et connectez-vous, puis actualisez."
            case .german: return "Führe `agy` im Terminal aus und melde dich an, danach aktualisieren."
            case .japanese: return "ターミナルで `agy` を実行してサインインし、更新してください。"
            case .korean: return "터미널에서 `agy`를 실행하여 로그인한 후 새로고침하세요."
            case .chineseSimplified: return "在终端中运行 `agy` 并登录，然后刷新。"
            }
        case (.gemini, .accessDenied):
            switch lang {
            case .english: return "Allow Keychain access for the `gemini` credential, then refresh."
            case .spanish: return "Permite el acceso al Llavero para las credenciales de `gemini`, luego actualiza."
            case .french: return "Autorisez l'accès au Trousseau pour l'identifiant `gemini`, puis actualisez."
            case .german: return "Erlaube den Schlüsselbund-Zugriff für Anmeldedaten von `gemini`, danach aktualisieren."
            case .japanese: return "`gemini` 資格情報のキーチェーンアクセスを許可し、更新してください。"
            case .korean: return "`gemini` 자격 증명에 대한 키체인 접근을 허용한 후 새로고침하세요."
            case .chineseSimplified: return "允许对 `gemini` 凭据的钥匙串访问，然后刷新。"
            }
        case (.gemini, .sessionExpired):
            switch lang {
            case .english: return "Run `agy` in Terminal and sign in again."
            case .spanish: return "Ejecuta `agy` en la Terminal e inicia sesión de nuevo."
            case .french: return "Exécutez `agy` dans le Terminal et connectez-vous à nouveau."
            case .german: return "Führe `agy` im Terminal aus und melde dich erneut an."
            case .japanese: return "ターミナルで `agy` を実行して再度サインインしてください。"
            case .korean: return "터미널에서 `agy`를 실행하여 다시 로그인하세요."
            case .chineseSimplified: return "在终端中运行 `agy` 并重新登录。"
            }
        case (.zai, .missingAuth), (.zai, .notLoggedIn):
            switch lang {
            case .english: return "Set `ZAI_API_KEY` in `~/.env`, then refresh."
            case .spanish: return "Configura `ZAI_API_KEY` en `~/.env`, luego actualiza."
            case .french: return "Définissez `ZAI_API_KEY` dans `~/.env`, puis actualisez."
            case .german: return "Setze `ZAI_API_KEY` in `~/.env` und aktualisiere dann."
            case .japanese: return "`~/.env` に `ZAI_API_KEY` を設定し、更新してください。"
            case .korean: return "`~/.env`에 `ZAI_API_KEY`를 설정한 후 새로고침하세요."
            case .chineseSimplified: return "在 `~/.env` 中设置 `ZAI_API_KEY`，然后刷新。"
            }
        case (.muse, .missingAuth), (.muse, .notLoggedIn):
            switch lang {
            case .english: return "Run `muse login` in Terminal, then refresh."
            case .spanish: return "Ejecuta `muse login` en la Terminal, luego actualiza."
            case .french: return "Exécutez `muse login` dans le Terminal, puis actualisez."
            case .german: return "Führe `muse login` im Terminal aus und aktualisiere dann."
            case .japanese: return "ターミナルで `muse login` を実行し、更新してください。"
            case .korean: return "터미널에서 `muse login`을 실행한 후 새로고침하세요."
            case .chineseSimplified: return "在终端中运行 `muse login`，然后刷新。"
            }
        case (.muse, .accessDenied):
            switch lang {
            case .english: return "Allow Keychain access for the `ai.meta.dev.credentials` credential, then refresh."
            case .spanish: return "Permite el acceso al Llavero para las credenciales de `ai.meta.dev.credentials`, luego actualiza."
            case .french: return "Autorisez l'accès au Trousseau pour l'identifiant `ai.meta.dev.credentials`, puis actualisez."
            case .german: return "Erlaube den Schlüsselbund-Zugriff für Anmeldedaten von `ai.meta.dev.credentials`, danach aktualisieren."
            case .japanese: return "`ai.meta.dev.credentials` 資格情報のキーチェーンアクセスを許可し、更新してください。"
            case .korean: return "`ai.meta.dev.credentials` 자격 증명에 대한 키체인 접근을 허용한 후 새로고침하세요."
            case .chineseSimplified: return "允许对 `ai.meta.dev.credentials` 凭据的钥匙串访问，然后刷新。"
            }
        case (.muse, .sessionExpired):
            switch lang {
            case .english: return "Run `muse login` in Terminal and sign in again."
            case .spanish: return "Ejecuta `muse login` en la Terminal e inicia sesión de nuevo."
            case .french: return "Exécutez `muse login` dans le Terminal et connectez-vous à nouveau."
            case .german: return "Führe `muse login` im Terminal aus und melde dich erneut an."
            case .japanese: return "ターミナルで `muse login` を実行して再度サインインしてください。"
            case .korean: return "터미널에서 `muse login`을 실행하여 다시 로그인하세요."
            case .chineseSimplified: return "在终端中运行 `muse login` 并重新登录。"
            }
        case (.alicloud, .missingAuth), (.alicloud, .notLoggedIn):
            switch lang {
            case .english: return "Sign in to the Model Studio console in Muon, or set `ALICLOUD_CONSOLE_TICKET` in `~/.env`, then refresh."
            case .spanish: return "Inicia sesión en la consola Model Studio en Muon, o configura `ALICLOUD_CONSOLE_TICKET` en `~/.env`, luego actualiza."
            case .french: return "Connectez-vous à la console Model Studio dans Muon, ou définissez `ALICLOUD_CONSOLE_TICKET` dans `~/.env`, puis actualisez."
            case .german: return "Melde dich in Muon bei der Model-Studio-Konsole an oder setze `ALICLOUD_CONSOLE_TICKET` in `~/.env`, danach aktualisieren."
            case .japanese: return "MuonでModel Studioコンソールにサインインするか、`~/.env` に `ALICLOUD_CONSOLE_TICKET` を設定し、更新してください。"
            case .korean: return "Muon에서 Model Studio 콘솔에 로그인하거나 `~/.env`에 `ALICLOUD_CONSOLE_TICKET`을 설정한 후 새로고침하세요."
            case .chineseSimplified: return "在 Muon 中登录 Model Studio 控制台，或在 `~/.env` 中设置 `ALICLOUD_CONSOLE_TICKET`，然后刷新。"
            }
        case (.alicloud, .sessionExpired):
            switch lang {
            case .english: return "Sign in to the Model Studio console again, then refresh."
            case .spanish: return "Vuelve a iniciar sesión en la consola Model Studio, luego actualiza."
            case .french: return "Reconnectez-vous à la console Model Studio, puis actualisez."
            case .german: return "Melde dich erneut bei der Model-Studio-Konsole an, danach aktualisieren."
            case .japanese: return "Model Studioコンソールに再度サインインし、更新してください。"
            case .korean: return "Model Studio 콘솔에 다시 로그인한 후 새로고침하세요."
            case .chineseSimplified: return "重新登录 Model Studio 控制台，然后刷新。"
            }
        case (.commandCode, .missingAuth), (.commandCode, .notLoggedIn), (.commandCode, .sessionExpired):
            switch lang {
            case .english: return "Run `command-code` in Terminal and sign in, then refresh."
            case .spanish: return "Ejecuta `command-code` en la Terminal e inicia sesión, luego actualiza."
            case .french: return "Exécutez `command-code` dans le Terminal et connectez-vous, puis actualisez."
            case .german: return "Führe `command-code` im Terminal aus und melde dich an, danach aktualisieren."
            case .japanese: return "ターミナルで `command-code` を実行してサインインし、更新してください。"
            case .korean: return "터미널에서 `command-code`를 실행하여 로그인한 후 새로고침하세요."
            case .chineseSimplified: return "在终端中运行 `command-code` 并登录，然后刷新。"
            }
        default:
            return nil
        }
    }
}

extension Loc {
    var bankedResets: String {
        switch lang {
        case .english: return "Banked resets"
        case .spanish: return "Reinicios guardados"
        case .french: return "Réinitialisations en réserve"
        case .german: return "Gespeicherte Zurücksetzungen"
        case .japanese: return "保存されたリセット"
        case .korean: return "저장된 초기화"
        case .chineseSimplified: return "已保存的重置"
        }
    }

    var applyBankedReset: String {
        switch lang {
        case .english: return "Apply"
        case .spanish: return "Aplicar"
        case .french: return "Appliquer"
        case .german: return "Anwenden"
        case .japanese: return "適用"
        case .korean: return "적용"
        case .chineseSimplified: return "应用"
        }
    }

    var applyResetButton: String {
        switch lang {
        case .english: return "Apply Reset"
        case .spanish: return "Aplicar reinicio"
        case .french: return "Appliquer la réinitialisation"
        case .german: return "Zurücksetzung anwenden"
        case .japanese: return "リセットを適用"
        case .korean: return "초기화 적용"
        case .chineseSimplified: return "应用重置"
        }
    }

    var bankedResetCancel: String {
        switch lang {
        case .english: return "Cancel"
        case .spanish: return "Cancelar"
        case .french: return "Annuler"
        case .german: return "Abbrechen"
        case .japanese: return "キャンセル"
        case .korean: return "취소"
        case .chineseSimplified: return "取消"
        }
    }

    var bankedResetQuestion: String {
        switch lang {
        case .english: return "Apply %@ reset?"
        case .spanish: return "¿Aplicar el reinicio de %@?"
        case .french: return "Appliquer la réinitialisation %@ ?"
        case .german: return "%@ zurücksetzen?"
        case .japanese: return "%@のリセットを適用しますか？"
        case .korean: return "%@ 초기화를 적용할까요?"
        case .chineseSimplified: return "应用 %@ 重置？"
        }
    }

    var bankedResetConfirmation: String {
        switch lang {
        case .english: return "%@ (%@). This resets the current usage windows now and cannot be undone."
        case .spanish: return "%@ (%@). Reinicia ahora los períodos de uso actuales y no se puede deshacer."
        case .french: return "%@ (%@). Les fenêtres d’utilisation actuelles seront réinitialisées immédiatement. Cette action est irréversible."
        case .german: return "%@ (%@). Die aktuellen Nutzungsfenster werden sofort zurückgesetzt. Dies kann nicht rückgängig gemacht werden."
        case .japanese: return "%@（%@）。現在の使用期間を今すぐリセットします。この操作は取り消せません。"
        case .korean: return "%@ (%@). 현재 사용 기간을 지금 초기화하며 되돌릴 수 없습니다."
        case .chineseSimplified: return "%@（%@）。将立即重置当前用量周期，且无法撤销。"
        }
    }

    var bankedResetExpired: String {
        switch lang {
        case .english: return "Expired"
        case .spanish: return "Caducado"
        case .french: return "Expiré"
        case .german: return "Abgelaufen"
        case .japanese: return "期限切れ"
        case .korean: return "만료됨"
        case .chineseSimplified: return "已过期"
        }
    }

    var bankedResetNoExpiry: String {
        switch lang {
        case .english: return "No expiry"
        case .spanish: return "Sin caducidad"
        case .french: return "Sans expiration"
        case .german: return "Kein Ablaufdatum"
        case .japanese: return "有効期限なし"
        case .korean: return "만료 없음"
        case .chineseSimplified: return "无到期时间"
        }
    }

    var bankedResetExpiresIn: String {
        switch lang {
        case .english: return "Expires in %@"
        case .spanish: return "Caduca en %@"
        case .french: return "Expire dans %@"
        case .german: return "Läuft in %@ ab"
        case .japanese: return "あと%@で期限切れ"
        case .korean: return "%@ 후 만료"
        case .chineseSimplified: return "%@后到期"
        }
    }

    var bankedResetAutoEnable: String {
        switch lang {
        case .english: return "Apply banked resets automatically before they expire"
        case .spanish: return "Aplicar los reinicios guardados automáticamente antes de que caduquen"
        case .french: return "Appliquer automatiquement les réinitialisations en réserve avant leur expiration"
        case .german: return "Gespeicherte Zurücksetzungen vor Ablauf automatisch anwenden"
        case .japanese: return "期限切れ前に保存されたリセットを自動適用"
        case .korean: return "저장된 초기화를 만료 전에 자동 적용"
        case .chineseSimplified: return "在到期前自动应用已保存的重置"
        }
    }

    var bankedResetLead: String {
        switch lang {
        case .english: return "Minutes before expiry: %d"
        case .spanish: return "Minutos antes de caducar: %d"
        case .french: return "Minutes avant expiration : %d"
        case .german: return "Minuten vor Ablauf: %d"
        case .japanese: return "有効期限の何分前：%d"
        case .korean: return "만료 전 시간(분): %d"
        case .chineseSimplified: return "到期前分钟数：%d"
        }
    }

    var bankedResetAutoDescription: String {
        switch lang {
        case .english: return "Runs while Token Watch is open, only for Claude/Codex resets that would otherwise expire unused."
        case .spanish: return "Funciona mientras Token Watch está abierto, solo para reinicios de Claude/Codex que caducarían sin usar."
        case .french: return "Fonctionne lorsque Token Watch est ouvert, uniquement pour les réinitialisations Claude/Codex qui expireraient sans être utilisées."
        case .german: return "Läuft bei geöffnetem Token Watch, nur für Claude/Codex-Zurücksetzungen, die sonst ungenutzt ablaufen würden."
        case .japanese: return "Token Watchの起動中、未使用のまま期限切れになるClaude/Codexのリセットのみを適用します。"
        case .korean: return "Token Watch가 열려 있는 동안 미사용 상태로 만료될 Claude/Codex 초기화에만 적용됩니다."
        case .chineseSimplified: return "仅在 Token Watch 打开时运行，只应用即将到期且未使用的 Claude/Codex 重置。"
        }
    }

    func bankedResetExpiry(_ reset: BankedReset, now: Date = .now) -> String {
        guard let date = reset.expiresAt else { return bankedResetNoExpiry }
        let seconds = date.timeIntervalSince(now)
        guard seconds > 0 else { return bankedResetExpired }
        if seconds < 86400 {
            let minutes = max(1, Int(seconds / 60))
            return String(format: bankedResetExpiresIn, "\(minutes / 60)h \(minutes % 60)m")
        }
        return date.formatted(.dateTime.month(.abbreviated).day().hour().minute().locale(Locale(identifier: lang.rawValue)))
    }

    func bankedResetStatus(_ status: String) -> String {
        let labels: [String: [String]] = [
            "available": ["Available", "Disponible", "Disponible", "Verfügbar", "利用可能", "사용 가능", "可用"],
            "redeeming": ["Applying", "Aplicando", "Application", "Wird angewendet", "適用中", "적용 중", "应用中"],
            "redeemed": ["Applied", "Aplicado", "Appliqué", "Angewendet", "適用済み", "적용됨", "已应用"],
            "paused": ["Paused", "En pausa", "En pause", "Pausiert", "一時停止", "일시 중지", "已暂停"],
            "unavailable": ["Unavailable", "No disponible", "Indisponible", "Nicht verfügbar", "利用不可", "사용 불가", "不可用"],
            "unknown": ["Unknown", "Desconocido", "Inconnu", "Unbekannt", "不明", "알 수 없음", "未知"]
        ]
        if status == "expired" { return bankedResetExpired }
        let index = AppLanguage.allCases.firstIndex(of: lang) ?? 0
        return (labels[status] ?? labels["unknown"]!)[index]
    }

    var bankedResetRemindersEnable: String {
        switch lang {
        case .english: return "Notify before banked resets expire"
        case .spanish: return "Avisar antes de que caduquen los reinicios guardados"
        case .french: return "Notifier avant l’expiration des réinitialisations en réserve"
        case .german: return "Vor Ablauf gespeicherter Zurücksetzungen benachrichtigen"
        case .japanese: return "保存されたリセットの期限切れ前に通知"
        case .korean: return "저장된 초기화 만료 전에 알림"
        case .chineseSimplified: return "在已保存的重置到期前通知"
        }
    }

    var bankedResetRemindersCaption: String {
        switch lang {
        case .english: return "24 h, 12 h, 4 h, 1 h and 15 min before expiry"
        case .spanish: return "24 h, 12 h, 4 h, 1 h y 15 min antes de caducar"
        case .french: return "24 h, 12 h, 4 h, 1 h et 15 min avant expiration"
        case .german: return "24 Std., 12 Std., 4 Std., 1 Std. und 15 Min. vor Ablauf"
        case .japanese: return "期限切れの24時間、12時間、4時間、1時間、15分前"
        case .korean: return "만료 24시간, 12시간, 4시간, 1시간 및 15분 전"
        case .chineseSimplified: return "到期前24小时、12小时、4小时、1小时和15分钟"
        }
    }

    var bankedResetRemindersDenied: String {
        switch lang {
        case .english: return "Notifications are off for Token Watch in System Settings."
        case .spanish: return "Las notificaciones de Token Watch están desactivadas en Ajustes del Sistema."
        case .french: return "Les notifications de Token Watch sont désactivées dans Réglages Système."
        case .german: return "Mitteilungen für Token Watch sind in den Systemeinstellungen deaktiviert."
        case .japanese: return "システム設定でToken Watchの通知がオフになっています。"
        case .korean: return "시스템 설정에서 Token Watch 알림이 꺼져 있습니다."
        case .chineseSimplified: return "系统设置中已关闭 Token Watch 的通知。"
        }
    }

    var bankedResetReminderManual: String {
        switch lang {
        case .english: return "Apply it from the Token Watch menu before then."
        case .spanish: return "Aplícalo desde el menú de Token Watch antes de esa fecha."
        case .french: return "Appliquez-la depuis le menu Token Watch avant cette échéance."
        case .german: return "Vorher über das Token Watch-Menü anwenden."
        case .japanese: return "期限までにToken Watchメニューから適用してください。"
        case .korean: return "만료 전에 Token Watch 메뉴에서 적용하세요."
        case .chineseSimplified: return "请在到期前从 Token Watch 菜单应用。"
        }
    }

    func bankedResetReminderExpiry(title: String, date: String) -> String {
        switch lang {
        case .english: return "“\(title)” expires \(date)."
        case .spanish: return "“\(title)” caduca el \(date)."
        case .french: return "« \(title) » expire le \(date)."
        case .german: return "„\(title)“ läuft am \(date) ab."
        case .japanese: return "「\(title)」の期限は\(date)です。"
        case .korean: return "“\(title)” 만료: \(date)."
        case .chineseSimplified: return "“\(title)”将于\(date)到期。"
        }
    }

    func bankedResetReminderAutomatic(minutes: Int) -> String {
        switch lang {
        case .english: return "Token Watch will apply it automatically \(minutes) minutes before it expires."
        case .spanish: return "Token Watch lo aplicará automáticamente \(minutes) minutos antes de que caduque."
        case .french: return "Token Watch l’appliquera automatiquement \(minutes) minutes avant son expiration."
        case .german: return "Token Watch wendet sie \(minutes) Minuten vor Ablauf automatisch an."
        case .japanese: return "Token Watchが期限の\(minutes)分前に自動適用します。"
        case .korean: return "Token Watch가 만료 \(minutes)분 전에 자동으로 적용합니다."
        case .chineseSimplified: return "Token Watch 将在到期前\(minutes)分钟自动应用。"
        }
    }

    func bankedResetReminderTitle(provider: String, minutes: Int) -> String {
        let hours = minutes / 60
        switch lang {
        case .english: return "\(provider) reset expires in " + (minutes == 15 ? "15 minutes" : hours == 1 ? "1 hour" : "\(hours) hours")
        case .spanish: return "El reinicio de \(provider) caduca en " + (minutes == 15 ? "15 minutos" : hours == 1 ? "1 hora" : "\(hours) horas")
        case .french: return "La réinitialisation \(provider) expire dans " + (minutes == 15 ? "15 minutes" : hours == 1 ? "1 heure" : "\(hours) heures")
        case .german: return "\(provider)-Zurücksetzung läuft in " + (minutes == 15 ? "15 Minuten" : hours == 1 ? "1 Stunde" : "\(hours) Stunden") + " ab"
        case .japanese: return "\(provider)のリセットは" + (minutes == 15 ? "15分" : "\(hours)時間") + "後に期限切れ"
        case .korean: return "\(provider) 초기화가 " + (minutes == 15 ? "15분" : "\(hours)시간") + " 후 만료됩니다"
        case .chineseSimplified: return "\(provider) 重置将在" + (minutes == 15 ? "15分钟" : "\(hours)小时") + "后到期"
        }
    }
}

extension Loc {
    private func historyText(_ values: [String]) -> String {
        values[AppLanguage.allCases.firstIndex(of: lang)!]
    }
    var usageHistory: String { historyText(["Usage History", "Historial de uso", "Historique d’utilisation", "Nutzungsverlauf", "使用履歴", "사용량 기록", "用量历史"]) }
    var historyAll: String { historyText(["All", "Todos", "Tout", "Alle", "すべて", "전체", "全部"]) }
    var historyProvider: String { historyText(["Provider", "Proveedor", "Fournisseur", "Anbieter", "プロバイダー", "제공업체", "提供商"]) }
    var historyRange: String { historyText(["Range", "Período", "Période", "Zeitraum", "期間", "기간", "范围"]) }
    var historyEmpty: String { historyText([
        "History builds up as Token Watch reads usage: a point every hour, or whenever usage moves by 1 %",
        "El historial crece cuando Token Watch lee el uso: un punto cada hora o cuando el uso cambia un 1 %",
        "L’historique se construit à chaque lecture : un point par heure ou à chaque variation de 1 %",
        "Der Verlauf wächst bei jeder Messung: ein Punkt pro Stunde oder bei einer Änderung um 1 %",
        "Token Watchの読み取りで履歴が蓄積されます。1時間ごと、または使用量が1 %変化するたびに記録します",
        "Token Watch가 사용량을 읽을 때 기록됩니다. 매시간 또는 사용량이 1 % 변할 때마다 점이 추가됩니다",
        "Token Watch 读取用量时积累历史：每小时或用量变化 1 % 时记录一个点"
    ]) }
    var historyNoReset: String { historyText(["No reset time", "Sin hora de reinicio", "Aucune date de réinitialisation", "Keine Rücksetzzeit", "リセット時刻なし", "초기화 시간 없음", "无重置时间"]) }
    var historyNotEnough: String { historyText(["Not enough history yet", "Aún no hay suficiente historial", "Historique encore insuffisant", "Noch nicht genug Verlauf", "履歴がまだ不足しています", "아직 기록이 부족합니다", "历史记录尚不足"]) }
    var historyUnavailable: String { historyText(["History storage unavailable", "Almacenamiento del historial no disponible", "Stockage de l’historique indisponible", "Verlaufsspeicher nicht verfügbar", "履歴ストレージを利用できません", "기록 저장소를 사용할 수 없습니다", "历史存储不可用"]) }
    var historyAverage: String { historyText(["Average pace", "Ritmo medio", "Rythme moyen", "Durchschnitt", "平均ペース", "평균 속도", "平均速度"]) }
    var historyReset: String { historyText(["Reset", "Reinicio", "Réinitialisation", "Zurücksetzung", "リセット", "초기화", "重置"]) }
    var historyLimit: String { historyText(["Limit", "Límite", "Limite", "Limit", "上限", "한도", "上限"]) }
    var historyTime: String { historyText(["Time", "Hora", "Heure", "Zeit", "時刻", "시간", "时间"]) }
    var historyValue: String { historyText(["Used (%)", "Usado (%)", "Utilisé (%)", "Verbraucht (%)", "使用率 (%)", "사용량 (%)", "已用 (%)"]) }
    func historyRangeLabel(_ range: UsageHistoryRange) -> String {
        switch range {
        case .all: historyAll
        case .day: historyText(["24h", "24 h", "24 h", "24 Std.", "24時間", "24시간", "24小时"])
        case .week: historyText(["7d", "7 d", "7 j", "7 T.", "7日", "7일", "7天"])
        case .month: historyText(["30d", "30 d", "30 j", "30 T.", "30日", "30일", "30天"])
        case .quarter: historyText(["90d", "90 d", "90 j", "90 T.", "90日", "90일", "90天"])
        case .year: historyText(["1y", "1 a", "1 an", "1 J.", "1年", "1년", "1年"])
        }
    }
    func historyLabel(_ series: UsageHistorySeries) -> String {
        switch series.window {
        case "five_hour": historyText(["5-hour", "5 horas", "5 heures", "5 Stunden", "5時間", "5시간", "5小时"])
        case "weekly" where series.kind == "Month": historyText(["Monthly", "Mensual", "Mensuel", "Monatlich", "月間", "월간", "每月"])
        case "weekly": historyText(["Weekly", "Semanal", "Hebdomadaire", "Wöchentlich", "週間", "주간", "每周"])
        default: series.label
        }
    }
    func historyTrend(kind: String) -> String {
        let hours = Int(UsageHistory.durations(kind: kind).lookback)
        let duration = hours == 72 ? historyText(["3 d", "3 d", "3 j", "3 T.", "3日", "3일", "3天"])
            : historyText(["\(hours) h", "\(hours) h", "\(hours) h", "\(hours) Std.", "\(hours)時間", "\(hours)시간", "\(hours)小时"])
        return historyText(["\(duration) trend", "Tendencia de \(duration)", "Tendance sur \(duration)", "\(duration)-Trend", "\(duration)の傾向", "\(duration) 추세", "\(duration)趋势"])
    }
    func historyProjection(rate: String, value: String, date: String, reachesLimit: Bool) -> String {
        let pace = historyText(["\(rate)%/h", "\(rate)%/h", "\(rate)%/h", "\(rate)%/Std.", "\(rate)%/時", "\(rate)%/시간", "\(rate)%/小时"])
        let outcome = reachesLimit
            ? historyText(["reaches 100% \(date)", "alcanza el 100% \(date)", "atteint 100% le \(date)", "erreicht 100% am \(date)", "\(date)に100%到達", "\(date)에 100% 도달", "于\(date)达到100%"])
            : historyText(["\(value)% at reset \(date)", "\(value)% al reiniciar \(date)", "\(value)% à la réinitialisation \(date)", "\(value)% bei Zurücksetzung \(date)", "\(date)のリセット時に\(value)%", "\(date) 초기화 시 \(value)%", "\(date)重置时\(value)%"])
        return pace + " · " + outcome
    }
}
