{
  name: "rottk2"
  version: "0.1.0"
  description: "ROTTK-2 — 三國志風_lazy grand strategy TUI (KOEI SG2 benchmark, original evolution)"
  author: "billycrew"
  min_pyro: "0.7.2"
  entry: "init.lua"
  vm: "main"

  activation: {
    on_command: {
      "rottk2:play"
    }
  }

  commands: {
    { id: "rottk2:play", desc: "ROTTK-2: Play" }
  }

  permissions: {
    fs: true
  }
}
