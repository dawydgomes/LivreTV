sub init()
    m.bg = m.top.findNode("bg")
    m.mark = m.top.findNode("mark")
    m.icon = m.top.findNode("icon")
    m.label = m.top.findNode("label")
end sub

sub onIcon()
    m.icon.uri = m.top.iconUri
end sub

sub onText()
    m.label.text = m.top.text
end sub

sub onLayout()
    if m.top.expanded
        m.bg.width = 340
    else
        m.bg.width = 80
    end if
    m.label.visible = m.top.expanded
    onMode()
end sub

sub onMode()
    mode = m.top.mode
    m.mark.visible = false
    if mode = "focused"
        m.bg.blendColor = "0x17A2D8FF"
        m.bg.opacity = 1
        m.icon.blendColor = "0xFFFFFFFF"
        m.label.color = "0xFFFFFFFF"
    else if mode = "selected"
        ' Seção aberta: realce discreto e marca azul na borda
        m.bg.blendColor = "0x222C38FF"
        m.bg.opacity = 1
        m.icon.blendColor = "0x17A2D8FF"
        m.label.color = "0xF2F5F8FF"
        m.mark.visible = not m.top.expanded
    else
        m.bg.opacity = 0
        m.icon.blendColor = "0x8C97A6FF"
        m.label.color = "0xB3BDC9FF"
    end if
end sub
