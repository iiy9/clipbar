import Carbon.HIToolbox
let model = Model()
var menu: MenuApp!
menu = MenuApp(symbol: "list.clipboard", onOpen: { model.search = ""; model.checkAccess() },
               panel: Panel(model: model) { menu.close() })
model.start()
HotKeys.add(Shortcut(kVK_ANSI_V, controlKey | cmdKey, "V")) { menu.toggle() }
menu.run()
