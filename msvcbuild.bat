:: ::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Copyright (c) 2025-2026 Jeffrey H. Johnson - johnsonjh.dev@gmail.com
:: Copyright (c) 2025-2026 The DPS8M Development Team
:: SPDX-License-Identifier: MIT
:: vim: set ft=dosbatch cc=80 :
:: scspell-id: b8e200c8-e441-11f1-838b-80ee73e9b8e7
:: ::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::

cl /Ob3 /GL /GS- /Gw /Oi /O2 /W4 /wd4996 /DLZ9ANS_WINTHREAD ^
   /Felz9ans.exe lz9ans.c %*

:: ::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: Local Variables:
:: mode: bat-mode
:: fill-column: 80
:: eval: (setq-local display-fill-column-indicator-column 80)
:: eval: (display-fill-column-indicator-mode 1)
:: End:
:: ::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
:: vim: set ft=dosbatch ai expandtab cc=80 :
:: ::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
