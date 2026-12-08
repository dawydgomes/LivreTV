sub init()
    m.top.scaleRotateCenter = [201, 65]
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.title = m.top.findNode("title")
    m.subtitle = m.top.findNode("subtitle")
end sub

sub onIcon()
    m.icon.uri = m.top.iconUri
end sub

sub onTitle()
    m.title.text = m.top.title
end sub

sub onSubtitle()
    m.subtitle.text = m.top.subtitle
end sub

sub onFocused()
    if m.top.focused
        m.top.scale = [1.04, 1.04]
        m.bg.blendColor = "0x17A2D8FF"
        m.icon.blendColor = "0xFFFFFFFF"
        m.subtitle.color = "0xE6F6FCFF"
    else
        m.top.scale = [1, 1]
        m.bg.blendColor = "0x18202AFF"
        m.icon.blendColor = "0x17A2D8FF"
        m.subtitle.color = "0x6E7A89FF"
    end if
end sub
