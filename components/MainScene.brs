' LivreTV - tela principal: seções Ao vivo, Filmes, Séries e Configurações.

' Lista pública de canais abertos do Brasil (projeto iptv-org)
function sampleUrl() as String
    return "https://iptv-org.github.io/iptv/countries/br.m3u"
end function

sub init()
    m.browse = m.top.findNode("browse")
    m.groupList = m.top.findNode("groupList")
    m.categoriesLabel = m.top.findNode("categoriesLabel")
    m.sideInfo = m.top.findNode("sideInfo")
    m.tabBar = m.top.findNode("tabBar")
    m.tabs = [m.top.findNode("tabLive"), m.top.findNode("tabMovies"), m.top.findNode("tabSeries"), m.top.findNode("tabSettings")]
    m.clock = m.top.findNode("clock")
    m.sectionTitle = m.top.findNode("sectionTitle")
    m.groupInfo = m.top.findNode("groupInfo")
    m.liveGrid = m.top.findNode("liveGrid")
    m.posterGrid = m.top.findNode("posterGrid")
    m.empty = m.top.findNode("empty")
    m.emptyIcon = m.top.findNode("emptyIcon")
    m.emptyMsg = m.top.findNode("emptyMsg")
    m.hints = m.top.findNode("hints")

    m.settingsPanel = m.top.findNode("settingsPanel")
    m.setUrl = m.top.findNode("setUrl")
    m.setContent = m.top.findNode("setContent")
    m.setFavs = m.top.findNode("setFavs")
    m.settingsButtons = m.top.findNode("settingsButtons")
    m.settingsError = m.top.findNode("settingsError")

    m.seriesView = m.top.findNode("seriesView")
    m.seriesPoster = m.top.findNode("seriesPoster")
    m.seriesGroup = m.top.findNode("seriesGroup")
    m.seriesTitle = m.top.findNode("seriesTitle")
    m.seriesMeta = m.top.findNode("seriesMeta")
    m.episodeList = m.top.findNode("episodeList")
    m.seriesHints = m.top.findNode("seriesHints")

    m.welcome = m.top.findNode("welcome")
    m.welcomeError = m.top.findNode("welcomeError")
    m.welcomeButtons = m.top.findNode("welcomeButtons")
    m.phoneCards = [m.top.findNode("welcomePhone"), m.top.findNode("settingsPhone")]

    m.player = m.top.findNode("player")
    m.osd = m.top.findNode("osd")
    m.osdLogo = m.top.findNode("osdLogo")
    m.osdNumber = m.top.findNode("osdNumber")
    m.osdTitle = m.top.findNode("osdTitle")
    m.osdGroup = m.top.findNode("osdGroup")
    m.osdStatus = m.top.findNode("osdStatus")
    m.osdHints = m.top.findNode("osdHints")

    m.loading = m.top.findNode("loading")
    m.loadingText = m.top.findNode("loadingText")
    m.spinner = m.top.findNode("spinner")
    m.spinner.poster.uri = "pkg:/images/spinner.png"

    m.toast = m.top.findNode("toast")
    m.toastText = m.top.findNode("toastText")
    m.osdTimer = m.top.findNode("osdTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.clockTimer = m.top.findNode("clockTimer")

    m.sideInfo.text = "IPTV livre e gratuito." + Chr(10) + "Versão " + CreateObject("roAppInfo").GetVersion()
    m.welcomeActions = ["type", "sample"]
    m.welcomeButtons.buttons = ["Digitar URL da lista M3U", "Usar lista de exemplo (canais abertos)"]
    m.settingsActions = ["type", "sample", "reload"]
    m.settingsButtons.buttons = ["Digitar nova URL da lista", "Usar lista de exemplo (canais abertos)", "Recarregar lista atual"]
    m.seriesHints.hints = [hint("", "OK", "Assistir"), hint("arrow_back", "", "Voltar")]
    m.osdHints.hints = [hint("swap_vert", "", "Trocar canal"), hint("asterisk", "", "Favoritar"), hint("arrow_back", "", "Sair")]

    m.groupList.observeField("itemFocused", "onGroupFocused")
    m.liveGrid.observeField("itemSelected", "onLiveSelected")
    m.posterGrid.observeField("itemSelected", "onPosterSelected")
    m.episodeList.observeField("itemSelected", "onEpisodeSelected")
    m.welcomeButtons.observeField("buttonSelected", "onWelcomeButton")
    m.settingsButtons.observeField("buttonSelected", "onSettingsButton")
    m.player.observeField("state", "onPlayerState")
    m.osdTimer.observeField("fire", "hideOsd")
    m.toastTimer.observeField("fire", "hideToast")
    m.clockTimer.observeField("fire", "updateClock")
    m.clockTimer.control = "start"
    updateClock()

    m.sections = ["live", "movies", "series", "settings"]
    m.sectionIdx = 0
    m.focusArea = "tabs"
    m.groupIdx = { live: 0, movies: 0, series: 0 }   ' categoria aberta em cada seção
    m.roots = {}       ' live / movies / series: ContentNode com as categorias
    m.lists = {}       ' itens da lista lateral de cada seção
    m.counts = invalid
    m.favNode = invalid
    m.favLoc = {}      ' url -> [categoria, posição] do canal original
    m.task = invalid
    m.view = "none"
    m.returnView = "browse"
    m.seriesShow = invalid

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

' ---------- Lista ----------

sub onBoot()
    if hasText(m.top.bootUrl) then regWrite("playlist", m.top.bootUrl)
    loadSavedPlaylist()
end sub

sub onRemotePlaylist()
    if not hasText(m.top.remotePlaylist) then return
    regWrite("playlist", m.top.remotePlaylist)
    if m.view = "player" then stopPlayback()
    loadSavedPlaylist()
end sub

sub loadSavedPlaylist()
    url = regRead("playlist")
    if hasText(url)
        loadPlaylist(url)
    else
        setWebStatus("none", "")
        showWelcome("")
    end if
end sub

sub savePlaylistAndLoad(url as String)
    regWrite("playlist", url)
    loadPlaylist(url)
end sub

sub loadPlaylist(url as String)
    if m.task <> invalid
        m.task.unobserveField("done")
        m.task.unobserveField("progress")
    end if
    m.loadingText.text = "Carregando sua lista..."
    setWebStatus("loading", "Carregando a lista na TV...")
    showView("loading")
    m.top.setFocus(true)
    m.task = CreateObject("roSGNode", "PlaylistTask")
    m.task.url = url
    m.task.favorites = loadFavorites()
    m.task.observeField("done", "onPlaylistLoaded")
    m.task.observeField("progress", "onPlaylistProgress")
    m.task.control = "run"
end sub

sub onPlaylistProgress()
    if m.task = invalid then return
    pct = m.task.progress.ToStr() + "%"
    m.loadingText.text = "Carregando sua lista... " + pct
    setWebStatus("loading", "Carregando a lista na TV... " + pct)
end sub

sub onPlaylistLoaded()
    task = m.task
    m.task = invalid
    if hasText(task.error)
        setWebStatus("error", task.error)
        if m.roots.live <> invalid
            ' Já existe uma lista carregada: mostra o erro nas Configurações
            showView("browse")
            selectSection(3)
            setFocusArea("settings")
            m.settingsError.text = task.error
        else
            showWelcome(task.error)
        end if
        return
    end if

    m.roots = { live: task.content, movies: task.movies, series: task.series }
    m.counts = task.counts
    msg = "Pronto na TV: " + countsText(m.counts)
    if m.counts.skipped > 0 then msg = msg + ". A lista é grande demais para o Roku: " + formatCount(m.counts.skipped) + " filmes e episódios ficaram de fora."
    setWebStatus("ok", msg)
    m.favLoc = task.favLoc
    buildFavNode()
    m.lists = { live: buildList("live"), movies: buildList("movies"), series: buildList("series") }
    m.groupIdx = { live: 0, movies: 0, series: 0 }
    if m.favNode.getChildCount() = 0 then m.groupIdx.live = 1
    m.settingsError.text = ""

    ' Abre na primeira seção que tiver conteúdo
    first = 0
    if m.counts.live = 0
        if m.counts.movies > 0
            first = 1
        else if m.counts.series > 0
            first = 2
        end if
    end if
    showView("browse")
    selectSection(first)
    enterContent()
end sub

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
        item.shortDescriptionLine1 = formatCount(g.getChildCount())
    end for
    return list
end function

' Escolhe um ícone pelo nome da categoria
function categoryIcon(title as String, section as String) as String
    t = LCase(title)
    rules = [
        ["favorit", "star"], ["notíc", "newspaper"], ["notic", "newspaper"], ["news", "newspaper"], ["jornal", "newspaper"],
        ["esport", "sports_soccer"], ["sport", "sports_soccer"], ["futebol", "sports_soccer"],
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

' ---------- Seções e foco ----------

function currentSection() as String
    return m.sections[m.sectionIdx]
end function

function currentGrid() as Object
    if currentSection() = "live" then return m.liveGrid
    return m.posterGrid
end function

function gridHasItems() as Boolean
    content = currentGrid().content
    if content = invalid then return false
    return content.getChildCount() > 0
end function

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

sub selectSection(idx as Integer)
    m.sectionIdx = idx
    section = currentSection()
    isSettings = (section = "settings")
    m.settingsPanel.visible = isSettings
    m.groupList.visible = not isSettings
    m.categoriesLabel.visible = not isSettings
    m.sideInfo.visible = isSettings
    m.liveGrid.visible = (section = "live")
    m.posterGrid.visible = not isSettings and section <> "live"
    hideEmpty()

    if isSettings
        m.sectionTitle.text = "Configurações"
        m.groupInfo.text = ""
        refreshSettings()
    else
        list = m.lists[section]
        gi = m.groupIdx[section]
        m.groupList.content = list
        if list.getChildCount() = 0
            m.sectionTitle.text = sectionName(section)
            m.groupInfo.text = ""
            currentGrid().content = invalid
            showEmpty(sectionIconName(section), "Sua lista não tem " + LCase(sectionName(section)) + ".")
        else
            if gi >= list.getChildCount() then gi = 0
            m.groupList.jumpToItem = gi
            showGroup(gi)
        end if
    end if
    updateTabs()
    updateHints()
end sub

function sectionName(section as String) as String
    if section = "live" then return "Canais ao vivo"
    if section = "movies" then return "Filmes"
    if section = "series" then return "Séries"
    return "Configurações"
end function

function sectionIconName(section as String) as String
    if section = "movies" then return "movie"
    if section = "series" then return "video_library"
    return "live_tv"
end function

sub onGroupFocused()
    section = currentSection()
    if section = "settings" then return
    idx = m.groupList.itemFocused
    if idx >= 0 and idx <> m.groupIdx[section] then showGroup(idx)
end sub

sub showGroup(index as Integer)
    section = currentSection()
    node = getGroupNode(section, index)
    if node = invalid then return
    m.groupIdx[section] = index
    count = node.getChildCount()
    m.sectionTitle.text = node.title
    if section = "live"
        m.groupInfo.text = pluralCount(count, "canal", "canais")
    else if section = "movies"
        m.groupInfo.text = pluralCount(count, "filme", "filmes")
    else
        m.groupInfo.text = pluralCount(count, "série", "séries")
    end if
    currentGrid().content = node

    if count > 0
        hideEmpty()
    else if section = "live" and index = 0
        showEmpty("star", "Nenhum favorito ainda." + Chr(10) + "Escolha um canal e aperte * no controle para favoritar.")
    else
        showEmpty(sectionIconName(section), "Esta categoria está vazia.")
    end if
end sub

sub showEmpty(icon as String, text as String)
    m.emptyIcon.uri = iconUri(icon)
    m.emptyMsg.text = text
    m.empty.visible = true
end sub

sub hideEmpty()
    m.empty.visible = false
end sub

sub setFocusArea(area as String)
    m.focusArea = area
    if area = "tabs"
        m.tabBar.setFocus(true)
    else if area = "list"
        m.groupList.setFocus(true)
    else if area = "grid"
        currentGrid().setFocus(true)
    else if area = "settings"
        m.settingsButtons.setFocus(true)
    end if
    updateTabs()
    updateHints()
end sub

' Desce das abas para o conteúdo da seção
sub enterContent()
    if currentSection() = "settings"
        setFocusArea("settings")
    else if gridHasItems()
        setFocusArea("grid")
    else if m.groupList.content <> invalid and m.groupList.content.getChildCount() > 0
        setFocusArea("list")
    else
        setFocusArea("tabs")
    end if
end sub

sub updateTabs()
    for i = 0 to m.tabs.Count() - 1
        mode = "idle"
        if i = m.sectionIdx
            if m.focusArea = "tabs"
                mode = "focused"
            else
                mode = "selected"
            end if
        end if
        m.tabs[i].mode = mode
    end for
end sub

sub updateHints()
    section = currentSection()
    area = m.focusArea
    if area = "tabs"
        h = [hint("swap_horiz", "", "Trocar seção"), hint("", "OK", "Entrar"), hint("arrow_back", "", "Sair")]
    else if area = "list"
        h = [hint("swap_vert", "", "Categorias"), hint("asterisk", "", "Configurações"), hint("arrow_back", "", "Menu")]
    else if area = "settings"
        h = [hint("", "OK", "Selecionar"), hint("arrow_back", "", "Menu")]
    else if section = "live"
        h = [hint("", "OK", "Assistir"), hint("asterisk", "", "Favoritar"), hint("arrow_back", "", "Categorias")]
    else if section = "series"
        h = [hint("", "OK", "Ver episódios"), hint("arrow_back", "", "Categorias")]
    else
        h = [hint("", "OK", "Assistir"), hint("arrow_back", "", "Categorias")]
    end if
    m.hints.hints = h
end sub

sub restoreBrowseFocus()
    if currentSection() <> "settings" and gridHasItems()
        setFocusArea("grid")
    else
        enterContent()
    end if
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
        openSeries(group.getChild(idx), group.title)
    else
        playVod(group, idx, false)
    end if
end sub

sub openSeries(show as Dynamic, groupTitle as String)
    if show = invalid then return
    m.seriesShow = show
    m.seriesPoster.uri = show.hdPosterUrl
    m.seriesGroup.text = UCase(groupTitle)
    m.seriesTitle.text = show.title
    m.seriesMeta.text = pluralCount(show.getChildCount(), "episódio", "episódios")
    m.episodeList.content = show
    showView("series")
    m.episodeList.setFocus(true)
end sub

sub onEpisodeSelected()
    if m.seriesShow <> invalid then playVod(m.seriesShow, m.episodeList.itemSelected, true)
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
        ' Desmarca também o canal original, caso a remoção venha da aba Favoritos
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
    if m.view = "browse" and currentSection() = "live" and m.groupIdx.live = 0
        showGroup(0)
        if m.favNode.getChildCount() = 0 then setFocusArea("list")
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
    m.osdStatus.color = "0xAEB9C6FF"
    m.osdStatus.text = "Carregando..."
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
            m.osdStatus.color = "0x5B8CFFFF"
            m.osdStatus.text = "AO VIVO"
        else if state = "buffering"
            m.osdStatus.color = "0xAEB9C6FF"
            m.osdStatus.text = "Carregando..."
        else if state = "error"
            if m.attemptIdx + 1 < m.attempts.Count()
                m.attemptIdx = m.attemptIdx + 1
                startAttempt()
            else
                m.osdStatus.color = "0xFF6B6BFF"
                m.osdStatus.text = "Canal indisponível"
                showOsd(true)
            end if
        else if state = "finished"
            m.osdStatus.color = "0xFF6B6BFF"
            m.osdStatus.text = "Transmissão encerrada"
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
    hideOsd()
    if m.returnView = "series"
        showView("series")
        m.episodeList.setFocus(true)
    else if m.roots.live <> invalid
        showView("browse")
        restoreBrowseFocus()
    end if
end sub

sub showOsd(persistent as Boolean)
    if m.playGroup = invalid then return
    item = m.playGroup.getChild(m.playIndex)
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
    label = playlistLabel()
    if label <> ""
        m.setUrl.text = label
    else
        m.setUrl.text = "Nenhuma lista configurada"
    end if
    if m.counts <> invalid then m.setContent.text = countsText(m.counts)
    n = 0
    if m.favNode <> invalid then n = m.favNode.getChildCount()
    m.setFavs.text = pluralCount(n, "canal favorito", "canais favoritos")
end sub

function countsText(c as Object) as String
    return pluralCount(c.live, "canal", "canais") + "   ·   " + pluralCount(c.movies, "filme", "filmes") + "   ·   " + pluralCount(c.series, "série", "séries")
end function

function isPlaylistUrl(url as String) as Boolean
    return LCase(Left(url, 4)) = "http" and Instr(1, url, "://") > 0 and Len(url) > 10
end function

' Endereço da lista, ou o nome do arquivo quando ela veio do celular
function playlistLabel() as String
    url = regRead("playlist")
    if not hasText(url) then return ""
    if isPlaylistUrl(url) then return url
    name = regRead("playlistName")
    if not hasText(name) then name = "lista.m3u"
    return "Arquivo enviado pelo celular: " + name
end function

' ---------- Configuração pelo celular ----------

sub onWebAddress()
    for each card in m.phoneCards
        card.address = m.web.address
    end for
end sub

sub setWebStatus(state as String, message as String)
    m.web.status = { state: state, url: playlistLabel(), message: message }
end sub

sub onWebRequest()
    req = m.web.request
    if req = invalid then return
    if req.action = "url" and not isPlaylistUrl(req.url)
        setWebStatus("error", "Endereço inválido. Use um link começando com http:// ou https://")
        return
    end if
    ' Fecha o teclado ou o vídeo que estiver na tela
    if m.top.dialog <> invalid then m.top.dialog.close = true
    if m.view = "player" then stopPlayback()
    if req.action = "url"
        savePlaylistAndLoad(req.url)
    else if req.action = "file"
        regWrite("playlistName", req.name)
        savePlaylistAndLoad(req.url)
    else
        runAction(req.action)
    end if
end sub

sub onSettingsButton()
    runAction(m.settingsActions[m.settingsButtons.buttonSelected])
end sub

sub onWelcomeButton()
    runAction(m.welcomeActions[m.welcomeButtons.buttonSelected])
end sub

sub runAction(action as String)
    if action = "type"
        openKeyboard()
    else if action = "sample"
        savePlaylistAndLoad(sampleUrl())
    else if action = "reload"
        loadSavedPlaylist()
    end if
end sub

sub showWelcome(message as String)
    m.welcomeError.text = message
    showView("welcome")
    m.welcomeButtons.setFocus(true)
end sub

sub openKeyboard()
    kb = CreateObject("roSGNode", "StandardKeyboardDialog")
    kb.title = "Endereço da lista M3U"
    kb.message = ["Exemplo: http://meuservidor.com/lista.m3u"]
    kb.buttons = ["Salvar", "Cancelar"]
    current = regRead("playlist")
    if hasText(current) and isPlaylistUrl(current)
        kb.text = current
    else
        kb.text = "http://"
    end if
    kb.observeField("buttonSelected", "onKeyboardButton")
    kb.observeField("wasClosed", "onKeyboardClosed")
    m.top.dialog = kb
end sub

sub onKeyboardButton()
    kb = m.top.dialog
    if kb = invalid then return
    url = kb.text.Trim()
    save = kb.buttonSelected = 0
    kb.close = true
    if not save then return
    if isPlaylistUrl(url)
        savePlaylistAndLoad(url)
    else
        showToast("Endereço inválido")
    end if
end sub

sub onKeyboardClosed()
    if m.view = "welcome"
        m.welcomeButtons.setFocus(true)
    else if m.view = "browse" and m.focusArea = "settings"
        m.settingsButtons.setFocus(true)
    end if
end sub

' ---------- Telas e avisos ----------

sub showView(name as String)
    m.view = name
    m.browse.visible = (name = "browse")
    m.seriesView.visible = (name = "series")
    m.welcome.visible = (name = "welcome")
    m.loading.visible = (name = "loading")
    if name = "loading"
        m.spinner.control = "start"
    else
        m.spinner.control = "stop"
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
end sub

' ---------- Controle remoto ----------

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.view = "player" then return handlePlayerKey(key)
    if m.view = "series" then return handleSeriesKey(key)
    if m.view = "browse" then return handleBrowseKey(key)
    return false
end function

function handleBrowseKey(key as String) as Boolean
    area = m.focusArea
    if area = "tabs"
        if key = "left"
            if m.sectionIdx > 0 then selectSection(m.sectionIdx - 1)
            return true
        else if key = "right"
            if m.sectionIdx < m.sections.Count() - 1 then selectSection(m.sectionIdx + 1)
            return true
        else if key = "down" or key = "OK"
            enterContent()
            return true
        end if
        ' Voltar nas abas fecha o app
        return false
    end if

    if area = "list"
        if key = "up" or key = "back"
            setFocusArea("tabs")
            return true
        else if key = "right"
            if gridHasItems() then setFocusArea("grid")
            return true
        else if key = "options"
            selectSection(3)
            setFocusArea("settings")
            return true
        end if
    else if area = "grid"
        if key = "up"
            setFocusArea("tabs")
            return true
        else if key = "left" or key = "back"
            setFocusArea("list")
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
        if key = "up" or key = "back"
            setFocusArea("tabs")
            return true
        end if
    end if
    return false
end function

function handleSeriesKey(key as String) as Boolean
    if key = "back"
        showView("browse")
        restoreBrowseFocus()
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
