# nvim-dap-js

> Advanced vscode-js-debug features in neovim

Powered by [`nvim-dap`](https://codeberg.org/mfussenegger/nvim-dap) and [`nvim-dap-view`](https://github.com/igorlfs/nvim-dap-view)

## Installation

> [!WARNING]  
> **Requires neovim 0.14+**

```lua
vim.pack.add({
 { src = "https://github.com/igorlfs/nvim-dap-js" },
})
```

## Features

The goal is matching all [notables features](https://github.com/microsoft/vscode-js-debug#notable-features) from vscode-js-debug:

- [x] Debug child processes, web workers, service workers, and worker threads
    - Feature from the adapter, needs no special implementation on the client side
- [x] Advanced Rename Support
    - Feature from the adapter, needs no special implementation on the client side
- [x] Conditional Exception Breakpoints
    - Standard feature from the protocol
    - Can be used with `nvim-dap-view`'s "exception view" (default binding `s`)
- [x] Step-in Targets
    - Standard feature from the protocol
    - `nvim-dap` supports this OOTB with

```lua
require"dap".step_into({ askForTargets = true })
```

- [x] Debug WebAssembly with DWARF symbols
    - Works OOTB but the setup is a bit awkward (see [instructions](https://github.com/microsoft/vscode-dwarf-debugging))
- [x] Return value interception
    - Feature from the adapter, needs no special implementation on the client side
    - Older versions of vscode-js-debug contain a [bug](https://github.com/microsoft/vscode-js-debug/issues/2466) that makes the edit requests fail
- [x] Excluded Callers
    - Implemented as a custom view for `nvim-dap-view`

<img width="873" height="111" alt="excluded callers view" src="https://github.com/user-attachments/assets/516cec53-fe7e-40be-89e8-84fb3258803b" />

- [x] Instrumentation breakpoints
    - Implemented as a custom view for `nvim-dap-view`

<img width="879" height="675" alt="instrumentation breakpoints view" src="https://github.com/user-attachments/assets/c8456e05-a970-4674-a78e-19db4c7678a5" />

## TODO

- [ ] **Pretty-print minified sources**
- [ ] Debug Node.js processes in the terminal
- [ ] Experimental Network View
- [ ] Profiling Support
