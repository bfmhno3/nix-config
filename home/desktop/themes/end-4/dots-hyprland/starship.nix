_: {
  add_newline = false;
  character = {
    error_symbol = "[ ](bold fg:244)";
    success_symbol = "[ ](bold fg:243)";
  };
  cmd_duration = {
    format = "[](bold fg:252)[󰪢 $duration](bold bg:252 fg:235)[](bold fg:252)";
    min_time = 0;
  };
  directory = {
    format = "[](bold fg:255)[󰉋 → $path]($style)[](bold fg:255)";
    home_symbol = " ";
    read_only = "  ";
    style = "bg:255 fg:240";
    substitutions = {
      Desktop = "  ";
      Documents = "  ";
      Downloads = "  ";
      GitHub = " 󰊤 ";
      Music = " 󰎈 ";
      Pictures = "  ";
      Videos = "  ";
    };
    truncation_length = 2;
    truncation_symbol = ".../";
  };
  fill = {
    style = "fg:245";
    symbol = "-";
  };
  format = ''
    $cmd_duration $directory$git_branch
      $character'';
  git_branch = {
    format = " 󰜥 [](bold fg:252)[$symbol $branch(:$remote_branch)](fg:235 bg:252)[ ](bold fg:252)";
    style = "bg: 252";
    symbol = "󰘬";
    truncation_length = 12;
    truncation_symbol = "";
  };
  git_commit = {
    commit_hash_length = 4;
    tag_symbol = " ";
  };
  git_state = {
    cherry_pick = "[🍒 PICKING](bold red)";
    format = "[\\($state( $progress_current of $progress_total)\\)]($style) ";
  };
  git_status = {
    ahead = " 🏎💨 ";
    behind = " 😰 ";
    conflicted = " 🏳 ";
    deleted = " 🗑 ";
    diverged = " 😵 ";
    modified = " 📝 ";
    renamed = " ✍️ ";
    staged = "[++\\($count\\)](green)";
    stashed = " 📦 ";
    untracked = " 🤷 ‍";
  };
  hostname = {
    disabled = false;
    format = "[•$hostname](bg:252 bold fg:235)[](bold fg:252)";
    ssh_only = false;
    trim_at = ".companyname.com";
  };
  line_break = {
    disabled = false;
  };
  memory_usage = {
    disabled = true;
    style = "bold dimmed green";
    symbol = " ";
    threshold = -1;
  };
  package = {
    disabled = true;
  };
  time = {
    disabled = true;
    format = "🕙[\\[ $time \\]]($style) ";
    time_format = "%T";
  };
  username = {
    disabled = false;
    format = "[](bold fg:252)[$user]($style)";
    show_always = true;
    style_root = "red bold";
    style_user = "bold bg:252 fg:235";
  };
}
