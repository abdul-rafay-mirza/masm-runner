# MASM Runner
Maze game in terminal made using MASM Assembly

# Controls

| Action | Key |
| :--- | :---: |
| Move Up | `W` |
| Move Left | `A` |
| Move Down | `S` |
| Move Right | `D` |

# Running the Code
## Linux
### Easiest way
Use the [MASM Runner](https://marketplace.visualstudio.com/items?itemName=istareatscreens.masm-runner]) extension for VScode to compile and run.

If you are getting performance issues with its terminal, you can run the `exe` using wine (after compiling with MASM Runner):
```
wine ./bin/masm_runner.exe
```
If this gives issuse use:
```
wineconsole ./bin/masm_runner.exe
```

# Windows
Use Visual Studio with the [MASM Runner](https://marketplace.visualstudio.com/items?itemName=istareatscreens.masm-runner]) library, or use MASM Runner like linux.

# Dependencies
- Irvine32

# References
- https://csc.csudh.edu/mmccullough/asm/help/
- https://learn.microsoft.com/en-us/windows/win32/inputdev/virtual-key-codes
- Assembly Language for x86 Processors 7th Edition - Kip Irvive