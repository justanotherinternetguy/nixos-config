{ pkgs, lib, inputs, ... }:

# Claude Code skills in ~/.claude/skills, linked read-only from pinned upstream
# repos. Skills synced from claude.ai (skills/synced) stay managed by Claude Code.
#
# Update the flake inputs (`inputs.*` below) with: nix flake update <input name>
# For the two fetched here, bump `tag` or `rev` and set `hash` to the one the failed build prints.
let
  # Only the skills folder: the whole repo is over 300 MB
  hyperframes = pkgs.fetchFromGitHub {
    owner = "heygen-com";
    repo = "hyperframes";
    tag = "v0.10.82";
    sparseCheckout = [ "skills" ];
    hash = "sha256-mWoHaMHaAP8MayU/ufPvgL4ojxWamSkeS2VompFfxuo=";
  };

  # Searchable styles, palettes, font pairings and UX rules. Only the skill: the
  # repo also holds a website and an npm installer.
  ui-ux-pro-max = pkgs.fetchFromGitHub {
    owner = "nextlevelbuilder";
    repo = "ui-ux-pro-max-skill";
    rev = "21b11dcd365909c6e9bb3f8a708a0d7e8d724d2e";
    sparseCheckout = [ ".claude/skills/ui-ux-pro-max" ];
    hash = "sha256-rWyOtnWKjL1zXEjupn8FO5R6/bDOwrT7cnHp1yFbe2M=";
  };

  from = src: names: lib.genAttrs names (name: "${src}/skills/${name}");
in
{
  programs.claude-code.skills =
    from inputs.social-media-skills [
      "brand-profile"
      "content-calendar"
      "content-pillars"
      "data-and-original-research"
      "design-and-templates"
      "engagement-routine"
      "hook-writer"
      "infographic-and-data-viz"
      "platform-specs-and-validation"
      "reply-and-comment-writer"
      "thread-writer"
      "voice-builder"
      "x-growth"
    ]
    // from inputs.anthropic-skills [
      "canvas-design"
      "frontend-design"
    ]
    # Interface design: direction and hierarchy, then motion and polish
    // {
      interface-design = "${inputs.interface-design-skill}/.claude/skills/interface-design";
      ui-ux-pro-max = "${ui-ux-pro-max}/.claude/skills/ui-ux-pro-max";
    }
    // from inputs.emil-skills [
      "emil-design-eng"
      "improve-animations"
    ]
    // from hyperframes [
      "hyperframes"
      "hyperframes-cli"
      "hyperframes-registry"
      "media-use"
      "reverse-any-video"
      "style-sampling"
    ];
}
