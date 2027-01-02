{
  audio.enable_overdrive = true;
  brightness.enable_ddcutil = false;
  location.custom_schedule = false;
  nightlight = {
    enabled = false;
    temperature_day = 6500;
    temperature_night = 5500;
  };
  shell = {
    polkit_agent = true;
    settings_show_advanced = true;
    greeter_sync = {
      auto_sync = true;
      privilege_command = "pkexec";
    };
  };
}
