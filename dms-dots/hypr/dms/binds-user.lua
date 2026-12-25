-- Screenshots (interactive region, full screen, window)
-- `~` без кавычек: exec_cmd передаёт строку в sh, поэтому путь раскрывается shell'ом.
hl.bind("Print",              hl.dsp.exec_cmd("dms screenshot -d ~/Pictures/Screenshots"))
hl.bind("CTRL + Print",       hl.dsp.exec_cmd("dms screenshot full -d ~/Pictures/Screenshots"))
hl.bind("CTRL + ALT + Print", hl.dsp.exec_cmd("dms screenshot window -d ~/Pictures/Screenshots"))
