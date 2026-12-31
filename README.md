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

- [x] Pretty-print minified sources
    - Call `:DapJSPrettySource` from a JS/TS file to open its prettified source
- [x] Experimental Network View
    - Implemented as a custom view for `nvim-dap-view`

<img width="880" height="522" alt="network view" src="https://github.com/user-attachments/assets/cde13ff4-99bc-4cd7-93e6-79cce152807c" />

## TODO

- [ ] **Profiling Support**
- [ ] Debug Node.js processes in the terminal

## Config

Defaults (no need to copy-paste):

```lua
local default_config = {
    views = {
        instrumentation = {
            label = "Instrumentation",
            trigger = "I",
            keymaps = {
                toggle = "<CR>",
                insert = "i",
                remove = "d",
                update = "u",
            },
        },
        excluded_callers = {
            label = "Excluded Callers",
            trigger = "X",
            keymaps = {
                clear = "x",
                remove = "d",
                jump_to_caller = "o",
                jump_to_target = "i",
            },
        },
        network = {
            label = "Network",
            trigger = "M",
            keymaps = {
                clear = "x",
                copy_url = "c",
                replay = "r",
                open_response_body = "o",
                to_curl = "<CR>",
            },
        },
    },
    icons = {
        enabled = " ",
        disabled = " ",
        pending = " ",
        finished = " ",
        unknown = " ",
        error = " ",
    },
}
```

Override the necessary fields using `vim.g.dap_js`:

```lua
---@type dapjs.Config
vim.g.dap_js = {
    views = {
        network = {
            -- Maybe you're into mnemonics
            trigger = "N",
        }
    },
    icons = {
        finished = " ",
    }
}
```

LSP autocompletion for the fields should work with LuaLS if your types are set up correctly. EmmyLuaLS is not supported.

To enable the views inside `nvim-dap-view`:

```lua
require("dap-view").setup({
    winbar = {
        sections = {
            -- ...
            "instrumentation",
            -- or
            "excluded-callers",
            -- or
            "network",
            -- ...
        },
    },
})
```

The instrumentation view only shows up when debugging with the chrome adapter. Similarly, the excluded callers view only shows up when there's at least a single excluded caller active. Likewise, the network view only shows up if there's traffic (at least a single request) for the current session.

## Sessions

If ['sessionoptions'](https://neovim.io/doc/user/options/#'sessionoptions') includes `global`, the following data is restored:

- The list of enabled instrumentation breakpoints
- XHR breakpoints
