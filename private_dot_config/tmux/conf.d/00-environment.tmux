# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Environment
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# Keep tmux's default SSH and desktop variables, including additions in 3.7.
# Reset first so reloading does not append duplicate entries.
# IBus variables are exported desktop-wide via ~/.config/environment.d/ibus.conf.
set-option -gu update-environment
set-option -ga update-environment "XMODIFIERS GTK_IM_MODULE QT_IM_MODULE DBUS_SESSION_BUS_ADDRESS"
