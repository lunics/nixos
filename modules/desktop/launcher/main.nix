{
  flake.aspects = { aspects, ... }:{
    launcher.includes = with aspects; [wofi onagre];
  };
}
