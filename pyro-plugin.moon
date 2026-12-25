{
  name: "rottk2"
  version: "0.10.3"
  description: "V ROTTK — vector-graphics Three Kingdoms grand strategy for pyro"
  author: "billycrew"
  min_pyro: "0.7.2"
  entry: "init.lua"
  vm: "main"
  standalone: true

  activation: {
    on_command: {
      "rottk2:play"
    }
  }

  commands: {
    { id: "rottk2:play", desc: "V ROTTK: Play" }
  }

  permissions: {
    fs: true
  }
}
