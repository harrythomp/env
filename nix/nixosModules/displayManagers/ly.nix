inputs:

{

    services.displayManager.ly = {
        enable = true;
        settings = {
            bigclock = "en";
            numlock = true;
            xinitrc = null;
            animation = "dur_file";
            dur_file_path = "${./ly-blackhole-smooth-240x67.dur}";
            full_color = true;
            session_log = ".local/state/ly-session.log";
        };
    };

}
