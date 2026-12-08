' LivreTV - tela principal: Início (com todas as opções), Ao vivo, Filmes,
' Séries, Configurações, login e player.

' Listas gratuitas de canais abertos
function freeLists() as Object
    return [
        { title: "Canais abertos do Brasil (iptv-com)", url: "https://raw.githubusercontent.com/iptv-com/iptv/main/lists/brazil.m3u" },
        { title: "Canais do mundo todo (iptv-com)", url: "https://raw.githubusercontent.com/iptv-com/iptv/main/lists/world.m3u" },
        { title: "Canais abertos do Brasil (iptv-org)", url: "https://iptv-org.github.io/iptv/countries/br.m3u" }
    ]
end function

sub init()
    m.backdrop = m.top.findNode("backdrop")
    m.shade = m.top.findNode("shade")
    m.browse = m.top.findNode("browse")
    m.clock = m.top.findNode("clock")
    m.date = m.top.findNode("date")
    m.hints = m.top.findNode("hints")

    m.homePanel = m.top.findNode("homePanel")
    m.greeting = m.top.findNode("greeting")
    m.homeSource = m.top.findNode("homeSource")
    m.homeAccount = m.top.findNode("homeAccount")
    m.tiles = [m.top.findNode("tileLive"), m.top.findNode("tileMovies"), m.top.findNode("tileSeries")]
    m.actions = [m.top.findNode("actSettings"), m.top.findNode("actLogin"), m.top.findNode("actFree"), m.top.findNode("actSaved")]
    m.actionNames = ["settings", "login", "free", "saved"]
    m.homeFavs = m.top.findNode("homeFavs")
    m.favsEmpty = m.top.findNode("favsEmpty")

    m.libraryPanel = m.top.findNode("libraryPanel")
    m.sectionIcon = m.top.findNode("sectionIcon")
    m.sectionName = m.top.findNode("sectionName")
    m.groupList = m.top.findNode("groupList")
    m.groupTitle = m.top.findNode("groupTitle")
    m.groupInfo = m.top.findNode("groupInfo")
    m.itemInfo = m.top.findNode("itemInfo")
    m.itemTitle = m.top.findNode("itemTitle")
    m.itemMeta = m.top.findNode("itemMeta")
    m.itemPlot = m.top.findNode("itemPlot")
    m.liveGrid = m.top.findNode("liveGrid")
    m.posterGrid = m.top.findNode("posterGrid")
    m.gridLoading = m.top.findNode("gridLoading")
    m.gridSpinner = m.top.findNode("gridSpinner")
    m.empty = m.top.findNode("empty")
    m.emptyIcon = m.top.findNode("emptyIcon")
    m.emptyMsg = m.top.findNode("emptyMsg")

    m.settingsPanel = m.top.findNode("settingsPanel")
    m.setKind = m.top.findNode("setKind")
    m.setUrl = m.top.findNode("setUrl")
    m.setAccount = m.top.findNode("setAccount")
    m.setContent = m.top.findNode("setContent")
    m.settingsList = m.top.findNode("settingsList")
    m.settingsError = m.top.findNode("settingsError")

    m.seriesView = m.top.findNode("seriesView")
    m.seriesPoster = m.top.findNode("seriesPoster")
    m.seriesGroup = m.top.findNode("seriesGroup")
    m.seriesTitle = m.top.findNode("seriesTitle")
    m.seriesMeta = m.top.findNode("seriesMeta")
    m.seriesPlot = m.top.findNode("seriesPlot")
    m.episodeList = m.top.findNode("episodeList")
    m.seriesLoading = m.top.findNode("seriesLoading")
    m.seriesSpinner = m.top.findNode("seriesSpinner")
    m.seriesLoadingText = m.top.findNode("seriesLoadingText")
    m.seriesHints = m.top.findNode("seriesHints")

    m.welcome = m.top.findNode("welcome")
    m.welcomeError = m.top.findNode("welcomeError")
    m.welcomeList = m.top.findNode("welcomeList")

    m.loginView = m.top.findNode("loginView")
    m.loginIcon = m.top.findNode("loginIcon")
    m.loginTitle = m.top.findNode("loginTitle")
    m.loginHelp = m.top.findNode("loginHelp")
    m.loginList = m.top.findNode("loginList")
    m.loginError = m.top.findNode("loginError")
    m.loginHints = m.top.findNode("loginHints")
    m.phoneCards = [m.top.findNode("welcomePhone"), m.top.findNode("settingsPhone"), m.top.findNode("loginPhone")]

    m.player = m.top.findNode("player")
    m.osd = m.top.findNode("osd")
    m.osdLogo = m.top.findNode("osdLogo")
    m.osdNumber = m.top.findNode("osdNumber")
    m.osdTitle = m.top.findNode("osdTitle")
    m.osdGroup = m.top.findNode("osdGroup")
    m.osdStatus = m.top.findNode("osdStatus")
    m.osdSpinner = m.top.findNode("osdSpinner")
    m.osdHints = m.top.findNode("osdHints")

    m.loading = m.top.findNode("loading")
    m.spinner = m.top.findNode("spinner")
    m.loadingTitle = m.top.findNode("loadingTitle")
    m.loadingText = m.top.findNode("loadingText")
    m.loadingSource = m.top.findNode("loadingSource")
    m.progressBar = m.top.findNode("progressBar")
    m.progressFill = m.top.findNode("progressFill")

    m.toast = m.top.findNode("toast")
    m.toastText = m.top.findNode("toastText")
    m.osdTimer = m.top.findNode("osdTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.clockTimer = m.top.findNode("clockTimer")
    m.catTimer = m.top.findNode("catTimer")

    m.seriesHints.hints = [hint("", "OK", "Assistir"), hint("arrow_back", "", "Voltar")]
    m.osdHints.hints = [hint("swap_vert", "", "Trocar canal"), hint("asterisk", "", "Favoritar"), hint("arrow_back", "", "Sair")]
    m.loginHints.hints = [hint("swap_vert", "", "Campos"), hint("", "OK", "Editar"), hint("arrow_back", "", "Voltar")]

    m.groupList.observeField("itemFocused", "onGroupFocused")
    m.groupList.observeField("itemSelected", "onGroupSelected")
    m.liveGrid.observeField("itemSelected", "onLiveSelected")
    m.posterGrid.observeField("itemSelected", "onPosterSelected")
    m.posterGrid.observeField("itemFocused", "updateItemInfo")
    m.homeFavs.observeField("itemSelected", "onHomeFavSelected")
    m.episodeList.observeField("itemSelected", "onEpisodeSelected")
    m.welcomeList.observeField("itemSelected", "onWelcomeSelected")
    m.settingsList.observeField("itemSelected", "onSettingsSelected")
    m.loginList.observeField("itemSelected", "onLoginSelected")
    m.player.observeField("state", "onPlayerState")
    m.osdTimer.observeField("fire", "hideOsd")
    m.toastTimer.observeField("fire", "hideToast")
    m.clockTimer.observeField("fire", "updateClock")
    m.catTimer.observeField("fire", "onCatTimer")
    m.clockTimer.control = "start"
    updateClock()

    m.sections = ["home", "live", "movies", "series", "settings"]
    m.sectionIdx = 0
    m.focusArea = "tiles"
    m.tileIdx = 0
    m.actionIdx = 0
    m.groupIdx = { live: 0, movies: 0, series: 0 }   ' categoria aberta em cada seção
    m.roots = {}       ' live / movies / series: ContentNode com as categorias
    m.lists = {}       ' itens da lista de categorias de cada seção
    m.mode = ""        ' "m3u" ou "xtream"
    m.source = invalid ' lista carregada
    m.pending = invalid
    m.loadOrigin = ""
    m.loadTask = invalid
    m.loadGen = 0
    m.counts = invalid ' contagens da lista M3U
    m.info = invalid   ' dados da conta Xtream
    m.favNode = invalid
    m.favLoc = {}      ' url -> [categoria, posição] do canal original
    m.catLoads = {}
    m.catErrors = {}
    m.view = "none"
    m.returnView = "browse"
    m.seriesShow = invalid
    m.seriesRef = invalid
    m.seriesTask = invalid
    m.seriesGroupTitle = ""
    m.loginMode = "login"
    m.loginForm = { server: "", user: "", pass: "", code: "" }
    m.loginActions = []
    m.kbField = ""
    m.dialogKind = ""
    m.dialogItems = []

    m.playMode = ""    ' "live" ou "vod"
    m.playGroup = invalid
    m.playGroupIdx = -1
    m.playIndex = -1
    m.attempts = []
    m.attemptIdx = 0
    m.vod = invalid

    ' Página de configuração para o celular
    m.web = CreateObject("roSGNode", "WebConfigTask")
    m.web.observeField("address", "onWebAddress")
    m.web.observeField("request", "onWebRequest")
    m.web.control = "run"
end sub

function hint(icon as String, key as String, text as String) as Object
    return { icon: icon, key: key, text: text }
end function

' Conteúdo para listas de MenuItem: [{ icon, title, value }]
function menuNode(items as Object) as Object
    root = CreateObject("roSGNode", "ContentNode")
    for each it in items
        n = root.createChild("ContentNode")
        n.title = it.title
        n.hdPosterUrl = iconUri(it.icon)
        if it.value <> invalid then n.shortDescriptionLine1 = it.value
    end for
    return root
end function

' ---------- Carregar a lista ----------

sub onBoot()
    if hasText(m.top.bootUrl)
        startSource(newM3uSource(m.top.bootUrl), "boot")
    else
        reloadSaved("boot")
    end if
end sub

sub onRemotePlaylist()
    if hasText(m.top.remotePlaylist) then startSource(newM3uSource(m.top.remotePlaylist), "web")
end sub

sub reloadSaved(origin as String)
    s = loadSource()
    if s <> invalid
        startSource(s, origin)
    else
        setWebStatus("none", "")
        showWelcome("")
    end if
end sub

' origin diz para onde voltar se der erro: "login", "welcome", "settings", "web", "boot"
sub startSource(src as Object, origin as String)
    cancelLoad()
    if m.view = "player" then stopPlayback()
    m.pending = src
    m.loadOrigin = origin
    if src.type = "xtream"
        m.loadingTitle.text = "Entrando no servidor"
    else
        m.loadingTitle.text = "Carregando sua lista"
    end if
    m.loadingSource.text = sourceLabel(src)
    setLoadingText("Preparando...", -1)
    setWebStatus("loading", "Carregando a lista na TV...")
    showView("loading")
    m.top.setFocus(true)

    if src.type = "xtream"
        t = CreateObject("roSGNode", "XtreamTask")
        t.account = src
        t.request = "login"
        t.observeField("done", "onXtreamLogin")
    else
        t = CreateObject("roSGNode", "PlaylistTask")
        t.url = src.url
        t.favorites = loadFavorites()
        t.observeField("done", "onM3uLoaded")
    end if
    t.observeField("stage", "onLoadProgress")
    t.observeField("progress", "onLoadProgress")
    m.loadTask = t
    t.control = "run"
end sub

sub cancelLoad()
    if m.loadTask = invalid then return
    m.loadTask.unobserveField("done")
    m.loadTask.unobserveField("stage")
    m.loadTask.unobserveField("progress")
    m.loadTask = invalid
end sub

sub onLoadProgress()
    t = m.loadTask
    if t = invalid then return
    text = t.stage
    if not hasText(text) then text = "Carregando..."
    pct = t.progress
    ' A lista M3U mostra a porcentagem só enquanto organiza os itens
    if pct >= 0 and m.pending <> invalid and m.pending.type = "m3u" then text = text + "  " + pct.ToStr() + "%"
    setLoadingText(text, pct)
    setWebStatus("loading", text)
end sub

sub setLoadingText(text as String, pct as Integer)
    m.loadingText.text = text
    m.progressBar.visible = pct >= 0
    if pct >= 0
        w = Int(600 * pct / 100)
        if w < 12 then w = 12
        m.progressFill.width = w
    end if
end sub

sub onXtreamLogin()
    t = m.loadTask
    if t = invalid then return
    cancelLoad()
    src = m.pending
    if hasText(t.error)
        if t.noApi and hasText(src.m3u)
            ' Não é painel Xtream: tenta o mesmo link como lista M3U comum
            startSource({ type: "m3u", url: src.m3u, name: "" }, m.loadOrigin)
            return
        end if
        loadFailed(t.error)
        return
    end if
    m.mode = "xtream"
    m.info = t.info
    m.counts = invalid
    m.roots = { live: t.live, movies: t.movies, series: t.series }
    m.favLoc = {}
    loadSucceeded(src)
end sub

sub onM3uLoaded()
    t = m.loadTask
    if t = invalid then return
    cancelLoad()
    if hasText(t.error)
        loadFailed(t.error)
        return
    end if
    m.mode = "m3u"
    m.info = invalid
    m.counts = t.counts
    m.roots = { live: t.content, movies: t.movies, series: t.series }
    m.favLoc = t.favLoc
    loadSucceeded(m.pending)
end sub

sub loadSucceeded(src as Object)
    m.source = src
    m.pending = invalid
    saveSource(src)
    m.loadGen = m.loadGen + 1
    m.catLoads = {}
    m.catErrors = {}
    m.seriesTask = invalid

    msg = "Pronto na TV: " + contentSummary()
    if m.counts <> invalid and m.counts.skipped > 0
        msg = msg + ". A lista é grande demais para o Roku: " + formatCount(m.counts.skipped) + " filmes e episódios ficaram de fora."
    end if
    setWebStatus("ok", msg)

    buildFavNode()
    m.lists = { live: buildList("live"), movies: buildList("movies"), series: buildList("series") }
    m.groupIdx = { live: 0, movies: 0, series: 0 }
    if m.favNode.getChildCount() = 0 and m.lists.live.getChildCount() > 1 then m.groupIdx.live = 1
    m.settingsError.text = ""
    m.loginError.text = ""

    ' Primeiro bloco com conteúdo
    m.tileIdx = 0
    for i = 0 to 2
        if tileHasContent(m.sections[i + 1])
            m.tileIdx = i
            exit for
        end if
    end for
    showView("browse")
    selectSection(0)
    setFocusArea("tiles")
end sub

sub loadFailed(message as String)
    setWebStatus("error", message)
    if m.loadOrigin = "login"
        showLogin(m.loginMode, message, false)
    else if m.roots.live <> invalid
        ' Já existe uma lista carregada: mostra o erro nas Configurações
        showView("browse")
        selectSection(4)
        setFocusArea("settings")
        m.settingsError.text = message
    else
        showWelcome(message)
    end if
end sub

function tileHasContent(section as String) as Boolean
    root = m.roots[section]
    if root = invalid then return false
    return root.getChildCount() > 0
end function

function buildList(section as String) as Object
    list = CreateObject("roSGNode", "ContentNode")
    if section = "live"
        fav = list.createChild("ContentNode")
        fav.title = "Favoritos"
        fav.hdPosterUrl = iconUri("star")
        fav.shortDescriptionLine1 = m.favNode.getChildCount().ToStr()
    end if
    root = m.roots[section]
    for i = 0 to root.getChildCount() - 1
        g = root.getChild(i)
        item = list.createChild("ContentNode")
        item.title = g.title
        item.hdPosterUrl = iconUri(categoryIcon(g.title, section))
        if not isLazy(g) then item.shortDescriptionLine1 = formatCount(g.getChildCount())
    end for
    return list
end function

' Categoria Xtream que ainda não foi aberta
function isLazy(node as Dynamic) as Boolean
    if node = invalid then return false
    if not node.hasField("lazy") then return false
    return node.lazy = true
end function

' Escolhe um ícone pelo nome da categoria
function categoryIcon(title as String, section as String) as String
    t = LCase(title)
    rules = [
        ["favorit", "star"], ["sem categoria", "category"], ["outros", "category"], ["notíc", "newspaper"],
        ["cultura", "theater_comedy"], ["entreten", "sentiment_very_satisfied"], ["famíl", "child_care"],
        ["ciênc", "rocket_launch"], ["clima", "public"], ["viagem", "public"], ["ao ar livre", "pets"], ["notic", "newspaper"], ["news", "newspaper"], ["jornal", "newspaper"],
        ["esport", "sports_soccer"], ["sport", "sports_soccer"], ["futebol", "sports_soccer"], ["premiere", "sports_soccer"],
        ["sica", "music_note"], ["music", "music_note"], ["show", "music_note"],
        ["anima", "animation"], ["anime", "animation"], ["desenho", "animation"],
        ["infan", "child_care"], ["kids", "child_care"], ["crian", "child_care"],
        ["relig", "church"], ["gospel", "church"], ["educa", "school"], ["escola", "school"],
        ["legisl", "account_balance"], ["govern", "account_balance"], ["senado", "account_balance"],
        ["ação", "bolt"], ["acao", "bolt"], ["action", "bolt"], ["aventura", "bolt"],
        ["coméd", "sentiment_very_satisfied"], ["comed", "sentiment_very_satisfied"],
        ["terror", "skull"], ["horror", "skull"], ["suspense", "skull"],
        ["drama", "theater_comedy"], ["romanc", "favorite"], ["romant", "favorite"],
        ["ficç", "rocket_launch"], ["ficc", "rocket_launch"], ["sci-fi", "rocket_launch"],
        ["document", "public"], ["natureza", "pets"], ["culinár", "restaurant"], ["culinar", "restaurant"],
        ["lança", "new_releases"], ["lanca", "new_releases"], ["estreia", "new_releases"]
    ]
    for each r in rules
        if Instr(1, t, r[0]) > 0 then return r[1]
    end for
    if section = "movies" then return "movie"
    if section = "series" then return "video_library"
    return "live_tv"
end function

function contentSummary() as String
    if m.mode = "xtream"
        return pluralCount(m.roots.live.getChildCount(), "categoria de canais", "categorias de canais") + "   ·   " + pluralCount(m.roots.movies.getChildCount(), "de filmes", "de filmes") + "   ·   " + pluralCount(m.roots.series.getChildCount(), "de séries", "de séries")
    end if
    if m.counts = invalid then return ""
    c = m.counts
    return pluralCount(c.live, "canal", "canais") + "   ·   " + pluralCount(c.movies, "filme", "filmes") + "   ·   " + pluralCount(c.series, "série", "séries")
end function

function accountText() as String
    i = m.info
    if i = invalid then return sourceKindLabel(m.source)
    parts = []
    if i.trial = true
        parts.Push("Conta de teste ativa")
    else
        parts.Push("Conta ativa")
    end if
    if Left(i.expDate, 3) = "sem"
        parts.Push(i.expDate)
    else
        parts.Push("vence em " + i.expDate)
    end if
    n = 0
    if hasText(i.maxCons) then n = i.maxCons.ToInt()
    if n > 0 then parts.Push(pluralCount(n, "tela", "telas") + " ao mesmo tempo")
    return parts.Join("   ·   ")
end function

' ---------- Seções e foco ----------

function currentSection() as String
    return m.sections[m.sectionIdx]
end function

function isLibrary(section as String) as Boolean
    return section = "live" or section = "movies" or section = "series"
end function

function currentGrid() as Object
    if currentSection() = "live" then return m.liveGrid
    return m.posterGrid
end function

function gridHasItems() as Boolean
    if not isLibrary(currentSection()) then return false
    content = currentGrid().content
    if content = invalid then return false
    return content.getChildCount() > 0
end function

' Na seção Ao vivo a posição 0 da lista é Favoritos
function getGroupNode(section as String, index as Integer) as Dynamic
    if section = "live"
        if index = 0 then return m.favNode
        if m.roots.live = invalid then return invalid
        return m.roots.live.getChild(index - 1)
    end if
    root = m.roots[section]
    if root = invalid then return invalid
    return root.getChild(index)
end function

function rootIndex(section as String, listIdx as Integer) as Integer
    if section = "live" then return listIdx - 1
    return listIdx
end function

sub selectSection(idx as Integer)
    m.sectionIdx = idx
    section = currentSection()
    lib = isLibrary(section)
    m.homePanel.visible = (section = "home")
    m.settingsPanel.visible = (section = "settings")
    m.libraryPanel.visible = lib
    hideBackdrop()
    m.catTimer.control = "stop"

    if section = "home"
        refreshHome()
    else if section = "settings"
        refreshSettings()
    else
        m.sectionIcon.uri = iconUri(sectionIconName(section))
        m.sectionName.text = sectionName(section)
        m.liveGrid.visible = (section = "live")
        m.posterGrid.visible = (section <> "live")
        m.itemInfo.visible = false
        list = m.lists[section]
        m.groupList.content = list
        if list = invalid or list.getChildCount() = 0
            m.groupTitle.text = sectionName(section)
            m.groupInfo.text = ""
            currentGrid().content = invalid
            hideGridLoading()
            showEmpty(sectionIconName(section), "Sua lista não tem " + LCase(sectionName(section)) + ".")
        else
            gi = m.groupIdx[section]
            if gi >= list.getChildCount() then gi = 0
            m.groupList.jumpToItem = gi
            showGroup(gi)
        end if
    end if
    m.hints.translation = [520, 1010]
    if not lib then m.hints.translation = [120, 1010]
    updateHints()
end sub

function sectionName(section as String) as String
    if section = "live" then return "TV ao vivo"
    if section = "movies" then return "Filmes"
    if section = "series" then return "Séries"
    if section = "settings" then return "Configurações"
    return "Início"
end function

function sectionIconName(section as String) as String
    if section = "movies" then return "movie"
    if section = "series" then return "video_library"
    return "live_tv"
end function

sub onGroupFocused()
    section = currentSection()
    if not isLibrary(section) then return
    idx = m.groupList.itemFocused
    if idx >= 0 and idx <> m.groupIdx[section] then showGroup(idx)
end sub

' OK na categoria: entra na grade, ou tenta de novo se ela deu erro
sub onGroupSelected()
    section = currentSection()
    idx = m.groupList.itemSelected
    node = getGroupNode(section, idx)
    if isLazy(node)
        key = section + "|" + rootIndex(section, idx).ToStr()
        if m.catErrors.DoesExist(key)
            m.catErrors.Delete(key)
            showGroup(idx)
            requestCategory(section, idx)
        end if
    else if gridHasItems()
        setFocusArea("grid")
    end if
end sub

sub showGroup(index as Integer)
    section = currentSection()
    node = getGroupNode(section, index)
    if node = invalid then return
    m.groupIdx[section] = index
    m.groupTitle.text = node.title
    grid = currentGrid()
    hideEmpty()
    m.itemInfo.visible = false
    hideBackdrop()

    if isLazy(node)
        ' Categoria Xtream: os itens vêm do servidor quando ela fica um instante em foco
        m.groupInfo.text = ""
        grid.content = invalid
        key = section + "|" + rootIndex(section, index).ToStr()
        if m.catErrors.DoesExist(key)
            hideGridLoading()
            showEmpty("error", m.catErrors[key] + Chr(10) + "Aperte OK na categoria para tentar de novo.")
        else
            showGridLoading()
            m.catTimer.control = "stop"
            m.catTimer.control = "start"
        end if
        return
    end if

    hideGridLoading()
    count = node.getChildCount()
    if section = "live"
        m.groupInfo.text = pluralCount(count, "canal", "canais")
    else if section = "movies"
        m.groupInfo.text = pluralCount(count, "filme", "filmes")
    else
        m.groupInfo.text = pluralCount(count, "série", "séries")
    end if
    grid.content = node
    if count > 0
        grid.jumpToItem = 0
        if section <> "live" then updateItemInfo()
    else if section = "live" and index = 0
        showEmpty("star", "Nenhum favorito ainda." + Chr(10) + "Escolha um canal e aperte * no controle para favoritar.")
    else
        showEmpty(sectionIconName(section), "Esta categoria está vazia.")
    end if
end sub

sub showGridLoading()
    m.gridLoading.visible = true
    m.gridSpinner.control = "start"
end sub

sub hideGridLoading()
    m.gridLoading.visible = false
    m.gridSpinner.control = "stop"
end sub

sub showEmpty(icon as String, text as String)
    m.emptyIcon.uri = iconUri(icon)
    m.emptyMsg.text = text
    m.empty.visible = true
end sub

sub hideEmpty()
    m.empty.visible = false
end sub

' Filme ou série em foco: título, nota/ano/gênero, sinopse e capa ao fundo
sub updateItemInfo()
    section = currentSection()
    if m.view <> "browse" or (section <> "movies" and section <> "series") then return
    content = m.posterGrid.content
    item = invalid
    if content <> invalid
        idx = m.posterGrid.itemFocused
        if idx < 0 then idx = 0
        item = content.getChild(idx)
    end if
    if item = invalid
        m.itemInfo.visible = false
        hideBackdrop()
        return
    end if
    m.itemInfo.visible = true
    m.itemTitle.text = item.title
    meta = item.shortDescriptionLine2
    if item.getChildCount() > 0
        eps = pluralCount(item.getChildCount(), "episódio", "episódios")
        if hasText(meta)
            meta = eps + "  ·  " + meta
        else
            meta = eps
        end if
    end if
    m.itemMeta.text = meta
    m.itemPlot.text = item.description
    art = item.HDBackgroundImageUrl
    if not hasText(art) then art = item.hdPosterUrl
    showBackdrop(art)
end sub

sub showBackdrop(uri as Dynamic)
    if hasText(uri)
        m.backdrop.uri = uri
        m.backdrop.visible = true
        m.shade.visible = true
    else
        hideBackdrop()
    end if
end sub

sub hideBackdrop()
    m.backdrop.visible = false
    m.shade.visible = false
end sub

' ---------- Categorias Xtream (carregadas ao abrir) ----------

sub onCatTimer()
    section = currentSection()
    if m.view <> "browse" or not isLibrary(section) then return
    idx = m.groupIdx[section]
    if isLazy(getGroupNode(section, idx)) then requestCategory(section, idx)
end sub

sub requestCategory(section as String, listIdx as Integer)
    if m.mode <> "xtream" then return
    ri = rootIndex(section, listIdx)
    key = section + "|" + ri.ToStr()
    if m.catLoads.DoesExist(key) then return
    node = m.roots[section].getChild(ri)
    if node = invalid then return
    t = CreateObject("roSGNode", "XtreamTask")
    t.account = m.source
    t.request = "category"
    t.section = section
    t.catId = node.catId
    if section = "live" then t.favorites = loadFavorites()
    t.target = { section: section, rootIdx: ri, key: key, gen: m.loadGen }
    t.observeField("done", "onCategoryLoaded")
    m.catLoads[key] = t
    t.control = "run"
end sub

sub onCategoryLoaded(ev as Object)
    t = ev.getRoSGNode()
    tg = t.target
    if tg.gen <> m.loadGen then return   ' a lista foi trocada enquanto carregava
    m.catLoads.Delete(tg.key)
    section = tg.section
    root = m.roots[section]
    old = root.getChild(tg.rootIdx)
    if old = invalid then return
    listIdx = tg.rootIdx
    if section = "live" then listIdx = listIdx + 1

    if hasText(t.error)
        m.catErrors[tg.key] = t.error
    else
        node = t.result
        node.title = old.title
        root.replaceChild(node, tg.rootIdx)
        favLoc = t.favLoc
        if favLoc <> invalid
            for each url in favLoc
                m.favLoc[url] = favLoc[url]
            end for
        end if
        item = m.lists[section].getChild(listIdx)
        if item <> invalid then item.shortDescriptionLine1 = formatCount(node.getChildCount())
    end if
    if m.view = "browse" and currentSection() = section and m.groupIdx[section] = listIdx then showGroup(listIdx)
end sub

' ---------- Foco e menu lateral ----------

sub setFocusArea(area as String)
    m.focusArea = area
    if area = "tiles" or area = "actions"
        m.homePanel.setFocus(true)
    else if area = "favs"
        m.homeFavs.setFocus(true)
    else if area = "list"
        m.groupList.setFocus(true)
    else if area = "grid"
        currentGrid().setFocus(true)
    else if area = "settings"
        m.settingsList.setFocus(true)
    end if
    updateTiles()
    updateHints()
end sub

' Entra no conteúdo da seção aberta
sub enterContent()
    section = currentSection()
    if section = "home"
        setFocusArea("tiles")
    else if section = "settings"
        setFocusArea("settings")
    else if gridHasItems()
        setFocusArea("grid")
    else
        setFocusArea("list")
    end if
end sub

' Volta para o Início, com o bloco da seção que estava aberta em foco
sub goHome()
    section = currentSection()
    if section = "live" then m.tileIdx = 0
    if section = "movies" then m.tileIdx = 1
    if section = "series" then m.tileIdx = 2
    area = "tiles"
    if section = "settings"
        area = "actions"
        m.actionIdx = 0
    end if
    selectSection(0)
    setFocusArea(area)
end sub

sub updateTiles()
    for i = 0 to m.tiles.Count() - 1
        m.tiles[i].focused = (m.focusArea = "tiles" and i = m.tileIdx)
    end for
    for i = 0 to m.actions.Count() - 1
        m.actions[i].focused = (m.focusArea = "actions" and i = m.actionIdx)
    end for
end sub

sub updateHints()
    section = currentSection()
    area = m.focusArea
    if area = "tiles" or area = "actions"
        h = [hint("swap_horiz", "", "Escolher"), hint("", "OK", "Abrir"), hint("asterisk", "", "Configurações"), hint("arrow_back", "", "Sair")]
    else if area = "favs"
        h = [hint("", "OK", "Assistir"), hint("asterisk", "", "Tirar dos favoritos"), hint("arrow_back", "", "Voltar")]
    else if area = "list"
        h = [hint("swap_vert", "", "Categorias"), hint("asterisk", "", "Configurações"), hint("arrow_back", "", "Início")]
    else if area = "settings"
        h = [hint("", "OK", "Selecionar"), hint("arrow_back", "", "Início")]
    else if section = "live"
        h = [hint("", "OK", "Assistir"), hint("asterisk", "", "Favoritar"), hint("arrow_back", "", "Categorias")]
    else if section = "series"
        h = [hint("", "OK", "Ver episódios"), hint("arrow_back", "", "Categorias")]
    else
        h = [hint("", "OK", "Assistir"), hint("arrow_back", "", "Categorias")]
    end if
    m.hints.hints = h
end sub

' Volta para onde o foco estava antes do player ou da série
sub restoreBrowseFocus()
    area = m.focusArea
    if area = "grid" and not gridHasItems() then area = "list"
    if area = "favs" and m.homeFavs.content <> invalid and m.homeFavs.content.getChildCount() = 0 then area = "actions"
    setFocusArea(area)
    updateItemInfo()
end sub

' ---------- Início ----------

sub refreshHome()
    m.greeting.text = greetingText()
    m.homeSource.text = "Lista: " + sourceLabel(m.source)
    m.homeAccount.text = accountText()
    names = ["live", "movies", "series"]
    for i = 0 to 2
        m.tiles[i].subtitle = tileSubtitle(names[i])
    end for
    n = 0
    if m.favNode <> invalid
        m.homeFavs.content = m.favNode
        n = m.favNode.getChildCount()
    end if
    m.homeFavs.visible = n > 0
    m.favsEmpty.visible = (n = 0)
    m.actions[0].subtitle = "Lista, conta e celular"
    m.actions[1].subtitle = "Usuário e senha ou código"
    m.actions[2].subtitle = "Canais abertos"
    m.actions[3].subtitle = pluralCount(savedSources().Count(), "lista salva", "listas salvas")
    updateTiles()
end sub

sub runHomeAction()
    action = m.actionNames[m.actionIdx]
    if action = "settings"
        selectSection(4)
        setFocusArea("settings")
    else if action = "login"
        openLoginChoice()
    else
        runAction(action, "settings")
    end if
end sub

' Login: usuário e senha, ou código
sub openLoginChoice()
    m.dialogKind = "login"
    m.dialogItems = ["login", "code"]
    openChoiceDialog("Entrar com login", ["Use os dados do seu provedor (painel Xtream)."], ["Usuário e senha", "Código de acesso", "Cancelar"])
end sub

function greetingText() as String
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    h = now.GetHours()
    if h >= 5 and h < 12 then return "Bom dia"
    if h >= 12 and h < 18 then return "Boa tarde"
    return "Boa noite"
end function

function tileSubtitle(section as String) as String
    root = m.roots[section]
    if root = invalid then return ""
    if m.mode = "xtream"
        n = root.getChildCount()
        if n = 0 then return "Nada nesta lista"
        return pluralCount(n, "categoria", "categorias")
    end if
    if m.counts = invalid then return ""
    if section = "live" then n = m.counts.live
    if section = "movies" then n = m.counts.movies
    if section = "series" then n = m.counts.series
    if n = 0 then return "Nada nesta lista"
    if section = "live" then return pluralCount(n, "canal", "canais")
    if section = "movies" then return pluralCount(n, "filme", "filmes")
    return pluralCount(n, "série", "séries")
end function

sub onHomeFavSelected()
    idx = m.homeFavs.itemSelected
    if m.favNode <> invalid then playLive(m.favNode, 0, idx)
end sub

' ---------- Seleção ----------

sub onLiveSelected()
    group = getGroupNode("live", m.groupIdx.live)
    if group <> invalid then playLive(group, m.groupIdx.live, m.liveGrid.itemSelected)
end sub

sub onPosterSelected()
    section = currentSection()
    group = getGroupNode(section, m.groupIdx[section])
    if group = invalid then return
    idx = m.posterGrid.itemSelected
    if section = "series"
        openSeries(group, idx)
    else
        playVod(group, idx, false)
    end if
end sub

sub openSeries(group as Object, idx as Integer)
    show = group.getChild(idx)
    if show = invalid then return
    m.seriesShow = show
    m.seriesRef = { group: group, idx: idx }
    m.seriesGroupTitle = group.title
    fillSeriesHeader(show)
    showView("series")
    if show.hasField("seriesId") and show.getChildCount() = 0
        ' Série Xtream: os episódios vêm do servidor agora
        m.episodeList.visible = false
        m.seriesLoading.visible = true
        m.seriesSpinner.visible = true
        m.seriesSpinner.control = "start"
        m.seriesLoadingText.text = "Carregando episódios..."
        m.seriesView.setFocus(true)
        t = CreateObject("roSGNode", "XtreamTask")
        t.account = m.source
        t.request = "series"
        t.seriesId = show.seriesId
        t.observeField("done", "onSeriesLoaded")
        m.seriesTask = t
        t.control = "run"
    else
        showEpisodes(show)
    end if
end sub

sub fillSeriesHeader(show as Object)
    m.seriesPoster.uri = show.hdPosterUrl
    m.seriesGroup.text = UCase(m.seriesGroupTitle)
    m.seriesTitle.text = show.title
    meta = show.shortDescriptionLine2
    if show.getChildCount() > 0
        eps = pluralCount(show.getChildCount(), "episódio", "episódios")
        if hasText(meta)
            meta = eps + "  ·  " + meta
        else
            meta = eps
        end if
    end if
    m.seriesMeta.text = meta
    m.seriesPlot.text = show.description
    art = show.HDBackgroundImageUrl
    if not hasText(art) then art = show.hdPosterUrl
    showBackdrop(art)
end sub

sub showEpisodes(show as Object)
    m.seriesLoading.visible = false
    m.seriesSpinner.control = "stop"
    m.episodeList.visible = true
    m.episodeList.content = show
    m.episodeList.jumpToItem = 0
    m.episodeList.setFocus(true)
end sub

sub onSeriesLoaded(ev as Object)
    t = ev.getRoSGNode()
    if m.seriesTask = invalid or not t.isSameNode(m.seriesTask) then return
    m.seriesTask = invalid
    if hasText(t.error)
        m.seriesSpinner.control = "stop"
        m.seriesSpinner.visible = false
        m.seriesLoadingText.text = t.error
        return
    end if
    old = m.seriesShow
    show = t.result
    if not hasText(show.title) then show.title = old.title
    if not hasText(show.hdPosterUrl) then show.hdPosterUrl = old.hdPosterUrl
    if not hasText(show.description) then show.description = old.description
    if not hasText(show.shortDescriptionLine2) then show.shortDescriptionLine2 = old.shortDescriptionLine2
    if not hasText(show.HDBackgroundImageUrl) then show.HDBackgroundImageUrl = old.HDBackgroundImageUrl
    ' Guarda na categoria, para não pedir de novo
    ref = m.seriesRef
    cur = ref.group.getChild(ref.idx)
    if cur <> invalid and cur.isSameNode(old) then ref.group.replaceChild(show, ref.idx)
    m.seriesShow = show
    if m.view = "series"
        fillSeriesHeader(show)
        showEpisodes(show)
    end if
end sub

sub onEpisodeSelected()
    if m.seriesShow <> invalid then playVod(m.seriesShow, m.episodeList.itemSelected, true)
end sub

sub leaveSeries()
    m.seriesTask = invalid
    m.seriesSpinner.control = "stop"
    showView("browse")
    restoreBrowseFocus()
end sub

' ---------- Favoritos (canais ao vivo) ----------

function loadFavorites() as Object
    raw = regRead("favorites")
    if raw <> invalid
        data = ParseJson(raw)
        if type(data) = "roArray" then return data
    end if
    return []
end function

sub buildFavNode()
    m.favNode = CreateObject("roSGNode", "ContentNode")
    m.favNode.title = "Favoritos"
    for each f in loadFavorites()
        n = m.favNode.createChild("ContentNode")
        n.title = f.t
        n.url = f.u
        n.hdPosterUrl = logoOr(f.l)
        if type(f.h) = "roArray" then n.HttpHeaders = f.h
        n.addFields({ isFav: true })
    end for
end sub

sub setFavFlag(node as Object, value as Boolean)
    if node.hasField("isFav")
        node.isFav = value
    else
        node.addFields({ isFav: value })
    end if
end sub

sub toggleFavorite(item as Dynamic, groupIdx as Integer, itemIdx as Integer)
    if item = invalid then return
    url = item.url
    favs = loadFavorites()
    found = -1
    for i = 0 to favs.Count() - 1
        if favs[i].u = url
            found = i
            exit for
        end if
    end for

    if found >= 0
        favs.Delete(found)
        setFavFlag(item, false)
        ' Desmarca também o canal original, caso a remoção venha dos Favoritos
        loc = m.favLoc[url]
        if loc <> invalid and m.roots.live <> invalid
            g = m.roots.live.getChild(loc[0])
            if g <> invalid
                orig = g.getChild(loc[1])
                if orig <> invalid then setFavFlag(orig, false)
            end if
        end if
        m.favLoc.Delete(url)
        showToast("Removido dos favoritos")
    else
        favs.Push({ t: item.title, u: url, l: item.hdPosterUrl, h: item.HttpHeaders })
        setFavFlag(item, true)
        if groupIdx > 0 then m.favLoc[url] = [groupIdx - 1, itemIdx]
        showToast("Adicionado aos favoritos")
    end if

    regWrite("favorites", FormatJson(favs))
    buildFavNode()
    m.lists.live.getChild(0).shortDescriptionLine1 = m.favNode.getChildCount().ToStr()
    if m.view = "browse"
        section = currentSection()
        if section = "live" and m.groupIdx.live = 0
            showGroup(0)
            if m.favNode.getChildCount() = 0 then setFocusArea("list")
        else if section = "home"
            refreshHome()
            if m.favNode.getChildCount() = 0 and m.focusArea = "favs" then setFocusArea("actions")
        end if
    end if
end sub

' ---------- Player ----------

' Tenta formatos alternativos: muitos servidores entregam .ts e também .m3u8
function buildAttempts(url as String) as Object
    u = LCase(url)
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)

    if Right(u, 5) = ".m3u8" then return [{ url: url, format: "hls" }]
    if Right(u, 4) = ".mpd" then return [{ url: url, format: "dash" }]
    if Right(u, 4) = ".mp4" then return [{ url: url, format: "mp4" }]
    if Right(u, 4) = ".mkv" then return [{ url: url, format: "mkv" }]
    if Right(u, 3) = ".ts"
        base = Left(url, Len(u) - 3)
        return [{ url: base + ".m3u8" + Mid(url, Len(u) + 1), format: "hls" }, { url: url, format: "ts" }]
    end if
    return [{ url: url, format: "hls" }, { url: url, format: "ts" }]
end function

function vodFormat(url as String) as String
    u = LCase(url)
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)
    if Right(u, 4) = ".mkv" then return "mkv"
    if Right(u, 5) = ".m3u8" then return "hls"
    if Right(u, 4) = ".mpd" then return "dash"
    return "mp4"
end function

sub copyHeaders(src as Object, dst as Object)
    headers = src.HttpHeaders
    if type(headers) = "roArray" and headers.Count() > 0 then dst.HttpHeaders = headers
end sub

sub startPlayer(content as Object, withUI as Boolean)
    if m.view <> "player" then m.returnView = m.view
    showView("player")
    m.player.enableUI = withUI
    m.player.visible = true
    m.player.control = "stop"
    m.player.content = content
    m.player.control = "play"
    m.player.setFocus(true)
end sub

sub playLive(group as Object, groupIdx as Integer, index as Integer)
    item = group.getChild(index)
    if item = invalid then return
    m.playMode = "live"
    m.playGroup = group
    m.playGroupIdx = groupIdx
    m.playIndex = index
    m.attempts = buildAttempts(item.url)
    m.attemptIdx = 0
    startAttempt()
    showOsd(false)
end sub

sub startAttempt()
    item = m.playGroup.getChild(m.playIndex)
    attempt = m.attempts[m.attemptIdx]
    c = CreateObject("roSGNode", "ContentNode")
    c.title = item.title
    c.url = attempt.url
    c.streamFormat = attempt.format
    c.live = true
    c.HttpCertificatesFile = "common:/certs/ca-bundle.crt"
    copyHeaders(item, c)
    startPlayer(c, false)
    setOsdStatus("Carregando", "0xB3BDC9FF", true)
end sub

sub setOsdStatus(text as String, color as String, busy as Boolean)
    m.osdStatus.text = text
    m.osdStatus.color = color
    m.osdSpinner.visible = busy
    if busy
        m.osdStatus.translation = [1370, 840]
        m.osdSpinner.control = "start"
    else
        m.osdStatus.translation = [1440, 840]
        m.osdSpinner.control = "stop"
    end if
end sub

' Filmes e episódios usam a barra de reprodução nativa do Roku (avançar, voltar, pausar)
sub playVod(parent as Object, index as Integer, isSeries as Boolean)
    item = parent.getChild(index)
    if item = invalid then return
    m.playMode = "vod"
    m.vod = { parent: parent, index: index, isSeries: isSeries }
    hideOsd()
    c = CreateObject("roSGNode", "ContentNode")
    if isSeries
        c.title = parent.title + "  ·  " + item.shortDescriptionLine1 + "  " + item.title
    else
        c.title = item.title
    end if
    c.url = item.url
    c.streamFormat = vodFormat(item.url)
    c.HttpCertificatesFile = "common:/certs/ca-bundle.crt"
    c.hdPosterUrl = item.hdPosterUrl
    c.description = item.description
    copyHeaders(item, c)
    startPlayer(c, true)
end sub

function playNextEpisode() as Boolean
    v = m.vod
    if v = invalid then return false
    if not v.isSeries then return false
    if v.index + 1 >= v.parent.getChildCount() then return false
    m.episodeList.jumpToItem = v.index + 1
    playVod(v.parent, v.index + 1, true)
    return true
end function

sub onPlayerState()
    state = m.player.state
    if m.playMode = "vod"
        if state = "error"
            showToast("Não foi possível reproduzir este título")
            stopPlayback()
        else if state = "finished"
            if not playNextEpisode() then stopPlayback()
        end if
    else if m.playMode = "live"
        if state = "playing"
            setOsdStatus("AO VIVO", "0x17A2D8FF", false)
        else if state = "buffering"
            setOsdStatus("Carregando", "0xB3BDC9FF", true)
        else if state = "error"
            if m.attemptIdx + 1 < m.attempts.Count()
                m.attemptIdx = m.attemptIdx + 1
                startAttempt()
            else
                setOsdStatus("Canal indisponível", "0xFF6B6BFF", false)
                showOsd(true)
            end if
        else if state = "finished"
            setOsdStatus("Transmissão encerrada", "0xFF6B6BFF", false)
            showOsd(true)
        end if
    end if
end sub

sub zap(delta as Integer)
    if m.playGroup = invalid then return
    count = m.playGroup.getChildCount()
    if count = 0 then return
    idx = (m.playIndex + delta + count) mod count
    playLive(m.playGroup, m.playGroupIdx, idx)
    ' Ao sair do player, a grade fica no canal que estava passando
    if m.liveGrid.content <> invalid
        if m.liveGrid.content.isSameNode(m.playGroup) then m.liveGrid.jumpToItem = idx
    end if
end sub

sub stopPlayback()
    m.playMode = ""
    m.player.control = "stop"
    m.player.visible = false
    m.osdSpinner.control = "stop"
    hideOsd()
    if m.returnView = "series"
        showView("series")
        if m.seriesShow <> invalid then fillSeriesHeader(m.seriesShow)
        m.episodeList.setFocus(true)
    else if m.roots.live <> invalid
        showView("browse")
        restoreBrowseFocus()
    end if
end sub

sub showOsd(persistent as Boolean)
    if m.playGroup = invalid then return
    item = m.playGroup.getChild(m.playIndex)
    if item = invalid then return
    m.osdLogo.uri = logoOr(item.hdPosterUrl)
    m.osdNumber.text = (m.playIndex + 1).ToStr() + " / " + m.playGroup.getChildCount().ToStr()
    m.osdTitle.text = item.title
    m.osdGroup.text = m.playGroup.title
    m.osd.visible = true
    m.osdTimer.control = "stop"
    if not persistent then m.osdTimer.control = "start"
end sub

sub hideOsd()
    m.osd.visible = false
    m.osdTimer.control = "stop"
end sub

' ---------- Configurações ----------

sub refreshSettings()
    label = sourceLabel(m.source)
    if label = "" then label = "Nenhuma lista configurada"
    m.setKind.text = sourceKindLabel(m.source)
    m.setUrl.text = label
    if m.info <> invalid
        m.setAccount.text = accountText()
    else
        m.setAccount.text = "Lista sem login"
    end if
    n = 0
    if m.favNode <> invalid then n = m.favNode.getChildCount()
    m.setContent.text = contentSummary() + "   ·   " + pluralCount(n, "favorito", "favoritos")

    saved = savedSources().Count()
    m.settingsActions = ["login", "code", "m3u", "free", "saved", "reload"]
    focused = m.settingsList.itemFocused
    m.settingsList.content = menuNode([
        { icon: "person", title: "Entrar com usuário e senha", value: "Xtream" },
        { icon: "pin", title: "Entrar com código", value: "Xtream" },
        { icon: "keyboard", title: "Digitar link da lista M3U" },
        { icon: "public", title: "Listas gratuitas", value: "Canais abertos" },
        { icon: "format_list_bulleted", title: "Minhas listas", value: pluralCount(saved, "salva", "salvas") },
        { icon: "refresh", title: "Recarregar lista atual" }
    ])
    if focused > 0 then m.settingsList.jumpToItem = focused
end sub

sub onSettingsSelected()
    runAction(m.settingsActions[m.settingsList.itemSelected], "settings")
end sub

sub runAction(action as String, origin as String)
    if action = "login"
        showLogin("login", "", true)
    else if action = "code"
        showLogin("code", "", true)
    else if action = "m3u"
        openKeyboard("m3u")
    else if action = "free"
        openFreeLists()
    else if action = "saved"
        openSavedLists()
    else if action = "reload"
        reloadSaved(origin)
    end if
end sub

function viewOrigin() as String
    if m.view = "welcome" then return "welcome"
    if m.view = "login" then return "login"
    return "settings"
end function

' ---------- Boas-vindas ----------

sub showWelcome(message as String)
    m.welcomeError.text = message
    items = [
        { icon: "person", title: "Entrar com usuário e senha", value: "Xtream" },
        { icon: "pin", title: "Entrar com código", value: "Xtream" },
        { icon: "keyboard", title: "Digitar link da lista M3U" },
        { icon: "public", title: "Listas gratuitas", value: "Canais abertos" }
    ]
    m.welcomeActions = ["login", "code", "m3u", "free"]
    if loadSource() <> invalid
        ' A lista salva não carregou (sem internet, servidor fora do ar...)
        items.Unshift({ icon: "refresh", title: "Tentar carregar de novo", value: sourceLabel(loadSource()) })
        m.welcomeActions.Unshift("reload")
    end if
    if savedSources().Count() > 1
        items.Push({ icon: "format_list_bulleted", title: "Minhas listas" })
        m.welcomeActions.Push("saved")
    end if
    m.welcomeList.content = menuNode(items)
    showView("welcome")
    m.welcomeList.setFocus(true)
end sub

sub onWelcomeSelected()
    runAction(m.welcomeActions[m.welcomeList.itemSelected], "welcome")
end sub

' ---------- Login Xtream ----------

sub showLogin(mode as String, errorText as String, resetForm as Boolean)
    m.loginMode = mode
    if resetForm
        m.loginForm = { server: "", user: "", pass: "", code: "" }
        s = m.source
        if s <> invalid and s.type = "xtream"
            m.loginForm.server = s.server
            m.loginForm.user = s.user
            m.loginForm.pass = s.pass
            if s.user = s.pass then m.loginForm.code = s.user
        end if
    end if
    if mode = "code"
        m.loginIcon.uri = iconUri("pin")
        m.loginTitle.text = "Entrar com código"
        m.loginHelp.text = "Digite o endereço do servidor e o código de acesso que o seu provedor mandou."
        m.loginActions = ["server", "code", "submit"]
    else
        m.loginIcon.uri = iconUri("person")
        m.loginTitle.text = "Entrar com usuário e senha"
        m.loginHelp.text = "Use os dados que o seu provedor mandou: endereço do servidor (com a porta), usuário e senha."
        m.loginActions = ["server", "user", "pass", "submit"]
    end if
    m.loginError.text = errorText
    items = []
    for each a in m.loginActions
        items.Push(loginItem(a))
    end for
    m.loginList.content = menuNode(items)
    showView("login")
    m.loginList.setFocus(true)
    if errorText <> "" then m.loginList.jumpToItem = 0
end sub

function loginItem(action as String) as Object
    f = m.loginForm
    if action = "server" then return { icon: "dns", title: "Servidor", value: valueOrHint(f.server) }
    if action = "user" then return { icon: "person", title: "Usuário", value: valueOrHint(f.user) }
    if action = "pass"
        v = "Aperte OK para digitar"
        if f.pass <> "" then v = String(Len(f.pass), "*")
        return { icon: "password", title: "Senha", value: v }
    end if
    if action = "code" then return { icon: "pin", title: "Código", value: valueOrHint(f.code) }
    return { icon: "login", title: "Entrar" }
end function

function valueOrHint(v as String) as String
    if v = "" then return "Aperte OK para digitar"
    return v
end function

sub refreshLoginValues()
    content = m.loginList.content
    if content = invalid then return
    for i = 0 to m.loginActions.Count() - 1
        it = loginItem(m.loginActions[i])
        node = content.getChild(i)
        if node <> invalid and it.value <> invalid then node.shortDescriptionLine1 = it.value
    end for
end sub

sub onLoginSelected()
    action = m.loginActions[m.loginList.itemSelected]
    if action = "submit"
        submitLogin()
    else
        openKeyboard(action)
    end if
end sub

sub submitLogin()
    f = m.loginForm
    server = normalizeServer(f.server)
    if not isHttpUrl(server)
        m.loginError.text = "Digite o endereço do servidor, por exemplo http://servidor.com:8080"
        m.loginList.jumpToItem = 0
        return
    end if
    if m.loginMode = "code"
        if f.code = ""
            m.loginError.text = "Digite o código de acesso."
            m.loginList.jumpToItem = 1
            return
        end if
        src = newXtreamSource(server, f.code, f.code)
    else
        if f.user = "" or f.pass = ""
            m.loginError.text = "Digite o usuário e a senha."
            m.loginList.jumpToItem = 1
            return
        end if
        src = newXtreamSource(server, f.user, f.pass)
    end if
    startSource(src, "login")
end sub

sub leaveLogin()
    if m.roots.live <> invalid
        showView("browse")
        setFocusArea(m.focusArea)
    else
        showWelcome("")
    end if
end sub

' ---------- Teclado e diálogos ----------

sub openKeyboard(field as String)
    m.kbField = field
    kb = CreateObject("roSGNode", "StandardKeyboardDialog")
    kb.buttons = ["OK", "Cancelar"]
    f = m.loginForm
    if field = "m3u"
        kb.title = "Link da lista M3U"
        kb.message = ["Exemplo: http://meuservidor.com/lista.m3u", "Links get.php com usuário e senha entram como login, que carrega mais rápido."]
        kb.text = "http://"
        if m.source <> invalid and m.source.type = "m3u" and isHttpUrl(m.source.url) then kb.text = m.source.url
    else if field = "server"
        kb.title = "Servidor"
        kb.message = ["Endereço que o provedor mandou, com a porta.", "Exemplo: http://servidor.com:8080"]
        kb.text = f.server
        if kb.text = "" then kb.text = "http://"
    else if field = "user"
        kb.title = "Usuário"
        kb.text = f.user
    else if field = "pass"
        kb.title = "Senha"
        kb.text = f.pass
    else if field = "code"
        kb.title = "Código de acesso"
        kb.message = ["O código que o seu provedor mandou."]
        kb.text = f.code
    end if
    kb.observeField("buttonSelected", "onKeyboardButton")
    kb.observeField("wasClosed", "restoreFocus")
    m.top.dialog = kb
end sub

sub onKeyboardButton()
    kb = m.top.dialog
    if kb = invalid then return
    text = kb.text.Trim()
    ok = (kb.buttonSelected = 0)
    kb.close = true
    if not ok then return
    field = m.kbField
    if field = "m3u"
        if isHttpUrl(text)
            startSource(newM3uSource(text), viewOrigin())
        else
            showToast("Endereço inválido")
        end if
        return
    end if
    m.loginForm[field] = text
    refreshLoginValues()
    ' Já desce para o próximo campo
    if text <> ""
        idx = m.loginList.itemFocused
        if idx + 1 < m.loginActions.Count() then m.loginList.jumpToItem = idx + 1
    end if
end sub

sub openFreeLists()
    m.dialogKind = "free"
    m.dialogItems = freeLists()
    buttons = []
    for each l in m.dialogItems
        buttons.Push(l.title)
    end for
    buttons.Push("Cancelar")
    openChoiceDialog("Listas gratuitas", ["Canais abertos e gratuitos, transmitidos pelas próprias emissoras."], buttons)
end sub

sub openSavedLists()
    m.dialogKind = "saved"
    m.dialogItems = savedSources()
    curKey = ""
    if m.source <> invalid then curKey = sourceKey(m.source)
    buttons = []
    for each s in m.dialogItems
        label = sourceLabel(s)
        if sourceKey(s) = curKey then label = label + "  (atual)"
        buttons.Push(label)
    end for
    buttons.Push("Cancelar")
    openChoiceDialog("Minhas listas", ["As últimas listas que você usou nesta TV."], buttons)
end sub

sub openChoiceDialog(title as String, message as Object, buttons as Object)
    dlg = CreateObject("roSGNode", "StandardMessageDialog")
    dlg.title = title
    dlg.message = message
    dlg.buttons = buttons
    dlg.observeField("buttonSelected", "onChoiceButton")
    dlg.observeField("wasClosed", "restoreFocus")
    m.top.dialog = dlg
end sub

sub onChoiceButton()
    dlg = m.top.dialog
    if dlg = invalid then return
    idx = dlg.buttonSelected
    dlg.close = true
    if idx < 0 or idx >= m.dialogItems.Count() then return
    origin = viewOrigin()
    if m.dialogKind = "login"
        showLogin(m.dialogItems[idx], "", true)
    else if m.dialogKind = "free"
        startSource(newM3uSource(m.dialogItems[idx].url), origin)
    else if m.dialogKind = "saved"
        startSource(m.dialogItems[idx], origin)
    end if
end sub

sub restoreFocus()
    if m.view = "welcome"
        m.welcomeList.setFocus(true)
    else if m.view = "login"
        m.loginList.setFocus(true)
    else if m.view = "browse"
        setFocusArea(m.focusArea)
    else if m.view = "loading"
        m.top.setFocus(true)
    end if
end sub

' ---------- Configuração pelo celular ----------

sub onWebAddress()
    for each card in m.phoneCards
        card.address = m.web.address
    end for
end sub

sub setWebStatus(state as String, message as String)
    src = m.source
    if state = "loading" and m.pending <> invalid then src = m.pending
    m.web.status = { state: state, url: sourceLabel(src), message: message }
end sub

sub onWebRequest()
    req = m.web.request
    if req = invalid then return
    action = req.action
    src = invalid
    if action = "url"
        if not isHttpUrl(req.url)
            setWebStatus("error", "Endereço inválido. Use um link começando com http:// ou https://")
            return
        end if
        src = newM3uSource(req.url)
    else if action = "xtream"
        server = normalizeServer(req.server)
        if not isHttpUrl(server) or not hasText(req.user) or not hasText(req.pass)
            setWebStatus("error", "Preencha o servidor (com http://), o usuário e a senha.")
            return
        end if
        src = newXtreamSource(server, req.user, req.pass)
    else if action = "file"
        src = { type: "m3u", url: req.url, name: req.name }
    else if action = "sample"
        src = newM3uSource(freeLists()[0].url)
    end if

    ' Fecha o teclado ou o vídeo que estiver na tela
    if m.top.dialog <> invalid then m.top.dialog.close = true
    if src <> invalid
        startSource(src, "web")
    else if action = "reload"
        reloadSaved("web")
    end if
end sub

' ---------- Telas e avisos ----------

sub showView(name as String)
    m.view = name
    m.browse.visible = (name = "browse")
    m.seriesView.visible = (name = "series")
    m.welcome.visible = (name = "welcome")
    m.loginView.visible = (name = "login")
    m.loading.visible = (name = "loading")
    if name = "loading"
        m.spinner.control = "start"
    else
        m.spinner.control = "stop"
    end if
    if name <> "browse" and name <> "series" then hideBackdrop()
    if name <> "browse"
        m.catTimer.control = "stop"
        m.gridSpinner.control = "stop"
    end if
end sub

sub showToast(text as String)
    m.toastText.text = text
    m.toast.visible = true
    m.toastTimer.control = "stop"
    m.toastTimer.control = "start"
end sub

sub hideToast()
    m.toast.visible = false
end sub

sub updateClock()
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    m.clock.text = pad2(now.GetHours()) + ":" + pad2(now.GetMinutes())
    days = { Sunday: "domingo", Monday: "segunda-feira", Tuesday: "terça-feira", Wednesday: "quarta-feira", Thursday: "quinta-feira", Friday: "sexta-feira", Saturday: "sábado" }
    months = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"]
    day = days[now.GetWeekday()]
    if day = invalid then day = ""
    m.date.text = day + ", " + now.GetDayOfMonth().ToStr() + " de " + months[now.GetMonth() - 1]
    if m.view = "browse" and currentSection() = "home" then m.greeting.text = greetingText()
end sub

' ---------- Controle remoto ----------

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.view = "player" then return handlePlayerKey(key)
    if m.view = "series" then return handleSeriesKey(key)
    if m.view = "browse" then return handleBrowseKey(key)
    if m.view = "login"
        if key = "back"
            leaveLogin()
            return true
        end if
        return false
    end if
    if m.view = "loading" and key = "back" and m.roots.live <> invalid
        ' Desiste da lista nova e volta para a que já estava carregada
        cancelLoad()
        m.pending = invalid
        setWebStatus("error", "Carregamento cancelado na TV.")
        showView("browse")
        restoreBrowseFocus()
        return true
    end if
    return false
end function

function handleBrowseKey(key as String) as Boolean
    area = m.focusArea

    ' Início: blocos grandes em cima, ações no meio, favoritos embaixo
    if area = "tiles"
        if key = "left"
            if m.tileIdx > 0 then m.tileIdx = m.tileIdx - 1
            updateTiles()
        else if key = "right"
            if m.tileIdx < m.tiles.Count() - 1 then m.tileIdx = m.tileIdx + 1
            updateTiles()
        else if key = "down"
            ' Coluna mais próxima na fileira de baixo (3 blocos em cima, 4 embaixo)
            m.actionIdx = Int((m.tileIdx * 2 + 1) * m.actions.Count() / (m.tiles.Count() * 2))
            setFocusArea("actions")
        else if key = "OK"
            selectSection(m.tileIdx + 1)
            enterContent()
        else if key = "options"
            selectSection(4)
            setFocusArea("settings")
        else if key = "back"
            return false   ' fecha o app
        end if
        return true
    end if

    if area = "actions"
        if key = "left"
            if m.actionIdx > 0 then m.actionIdx = m.actionIdx - 1
            updateTiles()
        else if key = "right"
            if m.actionIdx < m.actions.Count() - 1 then m.actionIdx = m.actionIdx + 1
            updateTiles()
        else if key = "up" or key = "back"
            m.tileIdx = Int((m.actionIdx * 2 + 1) * m.tiles.Count() / (m.actions.Count() * 2))
            setFocusArea("tiles")
        else if key = "down"
            if m.favNode <> invalid and m.favNode.getChildCount() > 0 then setFocusArea("favs")
        else if key = "OK"
            runHomeAction()
        else if key = "options"
            selectSection(4)
            setFocusArea("settings")
        end if
        return true
    end if

    if area = "favs"
        if key = "up" or key = "back"
            setFocusArea("actions")
        else if key = "options"
            idx = m.homeFavs.itemFocused
            if m.favNode <> invalid then toggleFavorite(m.favNode.getChild(idx), 0, idx)
        else if key <> "left" and key <> "right"
            return false
        end if
        return true
    end if

    if area = "list"
        if key = "back" or key = "left"
            goHome()
            return true
        else if key = "right"
            if gridHasItems() then setFocusArea("grid")
            return true
        else if key = "options"
            selectSection(4)
            setFocusArea("settings")
            return true
        end if
    else if area = "grid"
        if key = "left" or key = "back"
            setFocusArea("list")
            return true
        else if key = "up"
            return true
        else if key = "options"
            if currentSection() = "live"
                idx = m.liveGrid.itemFocused
                group = getGroupNode("live", m.groupIdx.live)
                if group <> invalid then toggleFavorite(group.getChild(idx), m.groupIdx.live, idx)
            end if
            return true
        end if
    else if area = "settings"
        if key = "back" or key = "left"
            goHome()
            return true
        end if
    end if
    return false
end function

function handleSeriesKey(key as String) as Boolean
    if key = "back"
        leaveSeries()
        return true
    end if
    return false
end function

function handlePlayerKey(key as String) as Boolean
    if key = "back"
        stopPlayback()
        return true
    end if
    ' Em filmes e séries as teclas ficam com a barra de reprodução do Roku
    if m.playMode <> "live" then return false

    if key = "up" or key = "channelup"
        zap(1)
    else if key = "down" or key = "channeldown"
        zap(-1)
    else if key = "play"
        if m.player.state = "paused"
            m.player.control = "resume"
        else
            m.player.control = "pause"
        end if
    else if key = "options"
        toggleFavorite(m.playGroup.getChild(m.playIndex), m.playGroupIdx, m.playIndex)
    else
        showOsd(false)
    end if
    return true
end function
