' LivreTV - ponto de entrada do app.
' Aceita a lista M3U por deep link: http://<ip-do-roku>:8060/launch/dev?playlist=<url>
sub Main(args as Dynamic)
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.setMessagePort(port)
    scene = screen.CreateScene("MainScene")
    screen.show()

    input = CreateObject("roInput")
    input.setMessagePort(port)

    launchUrl = ""
    if args <> invalid and args.playlist <> invalid then launchUrl = args.playlist
    scene.bootUrl = launchUrl

    while true
        msg = wait(0, port)
        msgType = type(msg)
        if msgType = "roSGScreenEvent"
            if msg.isScreenClosed() then return
        else if msgType = "roInputEvent"
            ' Lista enviada com o app já aberto
            info = msg.getInfo()
            if info <> invalid and info.playlist <> invalid then scene.remotePlaylist = info.playlist
        end if
    end while
end sub
