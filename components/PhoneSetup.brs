sub onAddress()
    address = m.top.address
    m.top.visible = Len(address) > 0
    m.top.findNode("qr").text = address
    ' Mostra só ip:porta, para quem preferir digitar no navegador
    m.top.findNode("addressLabel").text = address.Replace("http://", "").Replace("/", "")
end sub
