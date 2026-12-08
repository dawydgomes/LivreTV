sub init()
    m.top.scaleRotateCenter = [260, 150]
    m.ring = m.top.findNode("ring")
    m.tile = m.top.findNode("tile")
end sub

sub onTile()
    m.tile.uri = m.top.tileUri
end sub

sub onIcon()
    m.top.findNode("icon").uri = m.top.iconUri
end sub

sub onTitle()
    m.top.findNode("title").text = m.top.title
end sub

sub onSubtitle()
    m.top.findNode("subtitle").text = m.top.subtitle
end sub

sub onFocused()
    f = m.top.focused
    m.ring.visible = f
    if f
        m.top.scale = [1.04, 1.04]
        m.tile.opacity = 1
    else
        m.top.scale = [1, 1]
        m.tile.opacity = 0.8
    end if
end sub
