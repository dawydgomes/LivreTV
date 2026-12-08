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
        m.bg.blendColor = "0x17A2D8FF"
        if p > 0.5
            m.title.color = "0xFFFFFFFF"
            m.count.color = "0xF2F5F8FF"
            m.icon.blendColor = "0xFFFFFFFF"
        else
            m.title.color = "0xB3BDC9FF"
            m.count.color = "0x6E7A89FF"
            m.icon.blendColor = "0x8C97A6FF"
        end if
    else
        ' Lista sem foco: mantém uma marca discreta na categoria aberta
        m.bg.blendColor = "0x222C38FF"
        m.title.color = "0xB3BDC9FF"
        m.count.color = "0x6E7A89FF"
        if p > 0.5
            m.icon.blendColor = "0x17A2D8FF"
        else
            m.icon.blendColor = "0x8C97A6FF"
        end if
    end if
end sub
