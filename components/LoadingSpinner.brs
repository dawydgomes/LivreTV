sub init()
    m.track = m.top.findNode("track")
    m.arc = m.top.findNode("arc")
    m.icon = m.top.findNode("icon")
    m.spin = m.top.findNode("spin")
    m.pulse = m.top.findNode("pulse")
    onSize()
end sub

sub onSize()
    s = m.top.size
    for each p in [m.track, m.arc]
        p.width = s
        p.height = s
    end for
    m.arc.scaleRotateCenter = [s / 2, s / 2]
    i = s * 0.36
    m.icon.width = i
    m.icon.height = i
    m.icon.translation = [(s - i) / 2, (s - i) / 2]
end sub

sub onColor()
    m.arc.blendColor = m.top.color
    m.icon.blendColor = m.top.color
end sub

sub onIcon()
    m.icon.uri = m.top.iconUri
    m.icon.visible = Len(m.top.iconUri) > 0
end sub

sub onControl()
    if m.top.control = "start"
        m.spin.control = "start"
        if m.icon.visible then m.pulse.control = "start"
    else
        m.spin.control = "stop"
        m.pulse.control = "stop"
    end if
end sub
