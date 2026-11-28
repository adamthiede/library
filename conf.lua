function love.conf(t)
    t.version = "11.5"
    t.window.title = "The Mysterious Library"
    t.window.width = 640
    t.window.height = 480
    t.window.minwidth = 640
    t.window.minheight = 480
    t.window.resizable = true
    t.console = true

    t.modules.physics = false
    t.modules.joystick = false
end
