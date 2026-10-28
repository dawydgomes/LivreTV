sub init()
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.title = m.top.findNode("title")
    m.count = m.top.findNode("count")
    m.content = invalid
end sub

sub onContent()
    if m.content <> invalid then m.content.unobserveFieldScoped("shortDescriptionLine1")
    c = m.top.itemContent
    m.content = c
    if c = invalid then return
    ' A contagem de Favoritos muda quando o usuário favorita um canal
    c.observeFieldScoped("shortDescriptionLine1", "onCountChanged")
    m.title.text = c.title
    m.icon.uri = c.hdPosterUrl
    onCountChanged()
end sub

sub onCountChanged()
    if m.content <> invalid then m.count.text = m.content.shortDescriptionLine1
end sub

sub onFocus()
    p = m.top.focusPercent
    m.bg.opacity = p
    if m.top.listHasFocus
        m.bg.blendColor = "0x5B8CFFFF"
        if p > 0.5
            m.title.color = "0xFFFFFFFF"
            m.count.color = "0xE6EDF3FF"
            m.icon.blendColor = "0xFFFFFFFF"
        else
            m.title.color = "0xAEB9C6FF"
            m.count.color = "0x6B7888FF"
            m.icon.blendColor = "0x8B98A8FF"
        end if
    else
        ' Lista sem foco: mantém uma marca discreta na categoria aberta
        m.bg.blendColor = "0x1E2733FF"
        m.title.color = "0xAEB9C6FF"
        m.count.color = "0x6B7888FF"
        if p > 0.5
            m.icon.blendColor = "0x5B8CFFFF"
        else
            m.icon.blendColor = "0x8B98A8FF"
        end if
    end if
end sub
