sub init()
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.label = m.top.findNode("label")
end sub

sub onIcon()
    m.icon.uri = m.top.iconUri
end sub

sub onText()
    m.label.text = m.top.text
end sub

sub onWidth()
    m.bg.width = m.top.tabWidth
    m.label.width = m.top.tabWidth - 88
end sub

sub onMode()
    mode = m.top.mode
    if mode = "focused"
        m.bg.blendColor = "0x5B8CFFFF"
        m.bg.opacity = 1
        m.icon.blendColor = "0xFFFFFFFF"
        m.label.color = "0xFFFFFFFF"
    else if mode = "selected"
        ' Seção aberta, com o foco em outro lugar
        m.bg.blendColor = "0x1E2733FF"
        m.bg.opacity = 1
        m.icon.blendColor = "0x5B8CFFFF"
        m.label.color = "0xE6EDF3FF"
    else
        m.bg.opacity = 0
        m.icon.blendColor = "0x8B98A8FF"
        m.label.color = "0x8B98A8FF"
    end if
end sub
