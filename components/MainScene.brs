' Lista pública de canais abertos do Brasil (projeto iptv-org)
function sampleUrl() as String
    return "https://iptv-org.github.io/iptv/countries/br.m3u"
end function

sub init()
    m.browse = m.top.findNode("browse")
    m.groupList = m.top.findNode("groupList")
    m.grid = m.top.findNode("channelGrid")
    m.groupTitle = m.top.findNode("groupTitle")
    m.groupInfo = m.top.findNode("groupInfo")
    m.emptyMsg = m.top.findNode("emptyMsg")
    m.clock = m.top.findNode("clock")

    m.setup = m.top.findNode("setup")
    m.setupTitle = m.top.findNode("setupTitle")
    m.setupText = m.top.findNode("setupText")
    m.setupError = m.top.findNode("setupError")
    m.setupButtons = m.top.findNode("setupButtons")
    m.setupCurrent = m.top.findNode("setupCurrent")

    m.player = m.top.findNode("player")
    m.osd = m.top.findNode("osd")
    m.osdLogo = m.top.findNode("osdLogo")
    m.osdNumber = m.top.findNode("osdNumber")
    m.osdTitle = m.top.findNode("osdTitle")
    m.osdGroup = m.top.findNode("osdGroup")
    m.osdStatus = m.top.findNode("osdStatus")

    m.loading = m.top.findNode("loading")
    m.loadingText = m.top.findNode("loadingText")
    m.spinner = m.top.findNode("spinner")
    m.spinner.poster.uri = "pkg:/images/spinner.png"

    m.toast = m.top.findNode("toast")
    m.toastText = m.top.findNode("toastText")
    m.osdTimer = m.top.findNode("osdTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.clockTimer = m.top.findNode("clockTimer")

    m.groupList.observeField("itemFocused", "onGroupFocused")
    m.grid.observeField("itemSelected", "onChannelSelected")
    m.setupButtons.observeField("buttonSelected", "onSetupButton")
    m.player.observeField("state", "onPlayerState")
    m.osdTimer.observeField("fire", "hideOsd")
    m.toastTimer.observeField("fire", "hideToast")
    m.clockTimer.observeField("fire", "updateClock")
    m.clockTimer.control = "start"
    updateClock()

    m.task = invalid
    m.root = invalid        ' ContentNode: categorias > canais
    m.favNode = invalid     ' cópias dos favoritos
    m.favLoc = {}           ' url -> [categoria, posição] do canal original
    m.groupIndex = -1       ' 0 = Favoritos, n = m.root.getChild(n - 1)
    m.setupActions = []

    m.playGroup = invalid
    m.playGroupIdx = -1
    m.playIndex = -1
    m.attempts = []
    m.attemptIdx = 0
end sub

' ---------- Lista de canais ----------

sub onBoot()
    if hasText(m.top.bootUrl) then regWrite("playlist", m.top.bootUrl)
    loadSavedPlaylist()
end sub

sub onRemotePlaylist()
    if not hasText(m.top.remotePlaylist) then return
    regWrite("playlist", m.top.remotePlaylist)
    stopPlayback()
    loadSavedPlaylist()
end sub

sub loadSavedPlaylist()
    url = regRead("playlist")
    if hasText(url)
        loadPlaylist(url)
    else
        showSetup("")
    end if
end sub

sub savePlaylistAndLoad(url as String)
    regWrite("playlist", url)
    loadPlaylist(url)
end sub

sub loadPlaylist(url as String)
    if m.task <> invalid then m.task.unobserveField("done")
    showLoading("Carregando lista de canais...")
    m.task = CreateObject("roSGNode", "PlaylistTask")
    m.task.url = url
    m.task.favorites = loadFavorites()
    m.task.observeField("done", "onPlaylistLoaded")
    m.task.control = "run"
end sub

sub onPlaylistLoaded()
    task = m.task
    m.task = invalid
    hideLoading()
    if hasText(task.error)
        showSetup(task.error)
        return
    end if
    m.root = task.content
    m.favLoc = task.favLoc
    buildFavNode()
    buildGroupList()
    showBrowse()
end sub

sub buildGroupList()
    list = CreateObject("roSGNode", "ContentNode")
    fav = list.createChild("ContentNode")
    fav.title = "Favoritos"
    fav.shortDescriptionLine1 = m.favNode.getChildCount().ToStr()
    for i = 0 to m.root.getChildCount() - 1
        g = m.root.getChild(i)
        item = list.createChild("ContentNode")
        item.title = g.title
        item.shortDescriptionLine1 = g.getChildCount().ToStr()
    end for
    m.groupList.content = list

    ' Abre nos favoritos se houver algum; senão na primeira categoria
    start = 1
    if m.favNode.getChildCount() > 0 then start = 0
    m.groupList.jumpToItem = start
    showGroup(start)
end sub

function getGroupNode(index as Integer) as Dynamic
    if index = 0 then return m.favNode
    if m.root = invalid then return invalid
    return m.root.getChild(index - 1)
end function

sub onGroupFocused()
    if m.groupList.itemFocused <> m.groupIndex then showGroup(m.groupList.itemFocused)
end sub

sub showGroup(index as Integer)
    node = getGroupNode(index)
    if node = invalid then return
    m.groupIndex = index
    count = node.getChildCount()
    m.groupTitle.text = node.title
    m.groupInfo.text = countText(count)
    m.grid.content = node
    m.emptyMsg.visible = (count = 0)
    if index = 0
        m.emptyMsg.text = "Nenhum favorito ainda." + Chr(10) + "Escolha um canal e aperte * no controle para favoritar."
    else
        m.emptyMsg.text = "Esta categoria está vazia."
    end if
end sub

sub onChannelSelected()
    group = getGroupNode(m.groupIndex)
    if group <> invalid then playChannel(group, m.groupIndex, m.grid.itemSelected)
end sub

' ---------- Favoritos ----------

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

sub toggleFavorite(item as Object, groupIdx as Integer, itemIdx as Integer)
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
        if loc <> invalid and m.root <> invalid
            g = m.root.getChild(loc[0])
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
    m.groupList.content.getChild(0).shortDescriptionLine1 = m.favNode.getChildCount().ToStr()
    if m.groupIndex = 0 and m.browse.visible
        showGroup(0)
        if m.favNode.getChildCount() = 0 then m.groupList.setFocus(true)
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

sub playChannel(group as Object, groupIdx as Integer, index as Integer)
    item = group.getChild(index)
    if item = invalid then return
    m.playGroup = group
    m.playGroupIdx = groupIdx
    m.playIndex = index
    m.attempts = buildAttempts(item.url)
    m.attemptIdx = 0

    m.browse.visible = false
    m.player.visible = true
    m.player.setFocus(true)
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
    if type(item.HttpHeaders) = "roArray" and item.HttpHeaders.Count() > 0 then c.HttpHeaders = item.HttpHeaders

    m.player.control = "stop"
    m.player.content = c
    m.player.control = "play"
    m.osdStatus.color = "0xAEB9C6FF"
    m.osdStatus.text = "Carregando..."
end sub

sub onPlayerState()
    state = m.player.state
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
end sub

sub zap(delta as Integer)
    if m.playGroup = invalid then return
    count = m.playGroup.getChildCount()
    if count = 0 then return
    idx = (m.playIndex + delta + count) mod count
    playChannel(m.playGroup, m.playGroupIdx, idx)
    ' Ao sair do player, a grade fica no canal que estava passando
    if m.grid.content <> invalid and m.grid.content.isSameNode(m.playGroup) then m.grid.jumpToItem = idx
end sub

sub stopPlayback()
    m.player.control = "stop"
    m.player.visible = false
    hideOsd()
    if m.root <> invalid then showBrowse()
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

sub showSetup(message as String)
    hideLoading()
    m.browse.visible = false
    m.setup.visible = true
    url = regRead("playlist")

    m.setupActions = []
    labels = []
    if hasText(url)
        m.setupTitle.text = "Configurações"
        m.setupText.text = "Troque a lista de canais ou recarregue a atual para buscar novidades."
        m.setupCurrent.text = "Lista atual: " + url
        labels.Push("Recarregar lista atual")
        m.setupActions.Push("reload")
    else
        m.setupTitle.text = "Bem-vindo ao LivreTV"
        m.setupText.text = "Seu player de IPTV gratuito. Adicione o endereço (URL) de uma lista M3U para começar."
        m.setupCurrent.text = ""
    end if
    labels.Push("Digitar URL da lista M3U")
    m.setupActions.Push("type")
    labels.Push("Usar lista de exemplo (canais abertos)")
    m.setupActions.Push("sample")
    if m.root <> invalid
        labels.Push("Voltar aos canais")
        m.setupActions.Push("back")
    end if

    m.setupError.text = message
    m.setupButtons.buttons = labels
    m.setupButtons.setFocus(true)
end sub

sub onSetupButton()
    action = m.setupActions[m.setupButtons.buttonSelected]
    if action = "type"
        openKeyboard()
    else if action = "sample"
        savePlaylistAndLoad(sampleUrl())
    else if action = "reload"
        loadSavedPlaylist()
    else if action = "back"
        showBrowse()
    end if
end sub

sub openKeyboard()
    kb = CreateObject("roSGNode", "StandardKeyboardDialog")
    kb.title = "Endereço da lista M3U"
    kb.message = ["Exemplo: http://meuservidor.com/lista.m3u"]
    kb.buttons = ["Salvar", "Cancelar"]
    current = regRead("playlist")
    if hasText(current)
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
    if Instr(1, url, "://") > 0 and Len(url) > 10
        savePlaylistAndLoad(url)
    else
        showToast("Endereço inválido")
    end if
end sub

sub onKeyboardClosed()
    if m.setup.visible then m.setupButtons.setFocus(true)
end sub

' ---------- Telas e avisos ----------

sub showBrowse()
    m.setup.visible = false
    m.browse.visible = true
    if m.grid.content <> invalid and m.grid.content.getChildCount() > 0
        m.grid.setFocus(true)
    else
        m.groupList.setFocus(true)
    end if
end sub

sub showLoading(text as String)
    m.setup.visible = false
    m.browse.visible = false
    m.loadingText.text = text
    m.loading.visible = true
    m.spinner.control = "start"
    m.top.setFocus(true)
end sub

sub hideLoading()
    m.loading.visible = false
    m.spinner.control = "stop"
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
    if m.player.visible then return handlePlayerKey(key)
    if m.setup.visible then return handleSetupKey(key)
    if m.browse.visible then return handleBrowseKey(key)
    return false
end function

function handleBrowseKey(key as String) as Boolean
    if m.grid.hasFocus()
        if key = "left" or key = "back"
            m.groupList.setFocus(true)
            return true
        else if key = "options"
            group = getGroupNode(m.groupIndex)
            if group <> invalid then toggleFavorite(group.getChild(m.grid.itemFocused), m.groupIndex, m.grid.itemFocused)
            return true
        end if
    else if m.groupList.hasFocus()
        if key = "right"
            if m.grid.content <> invalid and m.grid.content.getChildCount() > 0 then m.grid.setFocus(true)
            return true
        else if key = "options"
            showSetup("")
            return true
        end if
    end if
    return false
end function

function handleSetupKey(key as String) as Boolean
    if key = "back" and m.root <> invalid
        showBrowse()
        return true
    end if
    return false
end function

function handlePlayerKey(key as String) as Boolean
    if key = "back"
        stopPlayback()
    else if key = "up" or key = "channelup"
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
