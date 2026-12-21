# Global skills for the Antigravity CLI (`agy`; programs.antigravity-cli is
# enabled in dev.nix). agy discovers user skills in ~/.gemini/config/skills,
# while home-manager's programs.antigravity-cli.skills writes them to
# ~/.gemini/antigravity-cli/skills, which agy does not scan. Declared in
# global.nix so herdr.nix and agentrun.nix can add skills on every machine;
# nothing is linked unless the CLI is enabled.
{
  config,
  lib,
  ...
}: {
  options.antigravity.skills = lib.mkOption {
    type = lib.types.attrsOf (lib.types.either lib.types.path lib.types.str);
    default = {};
    description = "Skill directories (each holding a SKILL.md) linked into ~/.gemini/config/skills/<name>.";
  };

  config = lib.mkIf config.programs.antigravity-cli.enable {
    home.file =
      lib.mapAttrs' (name: source:
        lib.nameValuePair ".gemini/config/skills/${name}" {
          inherit source;
          recursive = true;
        })
      config.antigravity.skills;
  };
}
