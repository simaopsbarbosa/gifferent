# finder layout is written into the disk image without requiring a logged-in finder.
files = [defines["app"]]
symlinks = {"Applications": "/Applications"}
background = "Brand/dmg-background.png"
window_rect = ((200, 200), (600, 360))
icon_locations = {"gifferent.app": (160, 148), "Applications": (440, 148)}
icon_size = 100
text_size = 14
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
