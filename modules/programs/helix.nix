{
  lib,
  lib',
  pkgs,
  config,
  ...
}:
let
  cfg = config.cfg.programs.helix;

  helix = pkgs.localPackages.helix-git;
  helixWrapped = pkgs.symlinkJoin {
    inherit (helix) meta;
    name = "${lib.getName helix}-wrapped";
    paths = [ helix ];
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    postBuild = ''
      wrapProgram $out/bin/hx --prefix PATH : ${
        lib.makeBinPath (
          builtins.concatLists [
            (lib.optional cfg.languages.rust.enable pkgs.rust-analyzer)
            (lib.optional cfg.languages.cpp.enable (
              pkgs.writeShellScriptBin "clangd" ''
                ${lib.getExe' pkgs.clang-tools "clangd"} "$@"
              ''
            ))
            (lib.optionals cfg.languages.python.enable (
              with pkgs;
              [
                basedpyright
                ruff
              ]
            ))
            (lib.optional cfg.languages.java.enable pkgs.jdt-language-server)
            (lib.optional cfg.languages.typst.enable pkgs.tinymist)
            (lib.optionals cfg.languages.markdown.enable (
              with pkgs;
              [
                marksman
                harper
              ]
            ))
            (lib.optional cfg.languages.yaml.enable pkgs.yaml-language-server)
            (lib.optionals cfg.languages.nu.enable (
              with pkgs;
              [
                nushell
                nu-lint
              ]
            ))
          ]
        )
      }
    '';
  };

  toml = pkgs.formats.toml { };
in
{
  options.cfg.programs.helix = {
    enable = lib.mkEnableOption "helix";
    defaultEditor = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Set Helix as the default editor.";
    };
    trueColor = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = "Override Helix's automatic terminal truecolor support detection.";
    };
    languages = {
      nix.enable = lib'.mkEnableTrueOption "nix";
      rust.enable = lib'.mkEnableTrueOption "rust";
      cpp.enable = lib'.mkEnableTrueOption "cpp";
      typescript.enable = lib'.mkEnableTrueOption "typescript";
      python.enable = lib'.mkEnableTrueOption "python";
      java.enable = lib'.mkEnableTrueOption "java";
      typst.enable = lib'.mkEnableTrueOption "typst";
      markdown.enable = lib'.mkEnableTrueOption "markdown";
      yaml.enable = lib'.mkEnableTrueOption "yaml";
      nu.enable = lib'.mkEnableTrueOption "nu";
    };
    integrations = {
      gitui.enable = lib'.mkEnableTrueOption "gitui";
      jjui.enable = lib'.mkEnableTrueOption "jjui";
    };
    extraConfig = lib.mkOption {
      inherit (toml) type;
      default = { };
      description = "Extra configuration for Helix.";
    };
  };
  config = lib.mkIf cfg.enable {
    hj = {
      packages = [ helixWrapped ];
      environment.sessionVariables = {
        EDITOR = lib.mkIf cfg.defaultEditor (lib.mkForce (lib.getExe helixWrapped));
      };
      xdg.config.files = {
        "helix/config.toml" = {
          generator = toml.generate "helix-config.toml";
          value = lib.mkMerge [
            {
              editor = lib.mkMerge [
                {
                  line-number = "relative";
                  soft-wrap.enable = true;
                  rainbow-brackets = true;
                  cursor-shape = {
                    insert = "bar";
                    select = "bar";
                  };
                  completion-timeout = 5;
                  completion-replace = true;
                  lsp.display-inlay-hints = true;
                  end-of-line-diagnostics = "hint";
                  inline-diagnostics.cursor-line = "hint";
                  indent-guides = {
                    render = true;
                    character = "╎";
                  };
                  statusline = {
                    left = [
                      "mode"
                      "spinner"
                    ];
                    center = [
                      "file-name"
                      "read-only-indicator"
                      "file-modification-indicator"
                    ];
                    right = [
                      "diagnostics"
                      "version-control"
                      "register"
                      "file-encoding"
                      "position"
                    ];
                  };
                }
                (lib.mkIf (cfg.trueColor != null) { true-color = cfg.trueColor; })
              ];
              keys = {
                insert = {
                  C-left = "move_prev_word_start";
                  C-right = [
                    "move_next_word_start"
                    "extend_char_right"
                  ];
                };
                normal = lib.mkMerge [
                  (lib.mkIf cfg.integrations.gitui.enable {
                    C-g = [
                      ":write-all"
                      ":new"
                      ":insert-output ${lib.getExe pkgs.gitui} >/dev/tty"
                      ":buffer-close!"
                      ":redraw"
                      ":reload-all"
                    ];
                  })
                  (lib.mkIf cfg.integrations.jjui.enable {
                    C-j = [
                      ":write-all"
                      ":new"
                      ":insert-output ${lib.getExe pkgs.jjui} >/dev/tty"
                      ":buffer-close!"
                      ":redraw"
                      ":reload-all"
                    ];
                  })
                ];
              };
            }
            cfg.extraConfig
          ];
        };
        "helix/languages.toml" = {
          generator = toml.generate "helix-languages-config.toml";
          value = {
            language = builtins.concatLists [
              (lib.optional cfg.languages.nix.enable {
                name = "nix";
                language-servers = [ "nib" ];
              })
              (lib.optional cfg.languages.rust.enable {
                name = "rust";
                language-servers = [ "rust-analyzer" ];
              })
              (lib.optional cfg.languages.cpp.enable {
                name = "cpp";
                language-servers = [ "clangd" ];
              })
              (lib.optionals cfg.languages.typescript.enable (
                map
                  (name: {
                    inherit name;
                    language-servers = [ "typescript-go" ];
                  })
                  [
                    "typescript"
                    "javascript"
                    "tsx"
                    "jsx"
                  ]
              ))
              (lib.optional cfg.languages.python.enable {
                name = "python";
                language-servers = [
                  "basedpyright"
                  "ruff"
                ];
              })
              (lib.optional cfg.languages.java.enable {
                name = "java";
                language-servers = [ "jdtls" ];
              })
              (lib.optional cfg.languages.typst.enable {
                name = "typst";
                language-servers = [ "tinymist" ];
              })
              (lib.optional cfg.languages.markdown.enable {
                name = "markdown";
                language-servers = [
                  "marksman"
                  "harper-ls"
                ];
              })
              (lib.optional cfg.languages.yaml.enable {
                name = "yaml";
                language-servers = [ "yaml-language-server" ];
              })
              (lib.optional cfg.languages.nu.enable {
                name = "nu";
                language-servers = [
                  "nu-lsp"
                  "nu-lint"
                ];
              })
            ];
            language-server = {
              nib = lib.mkIf cfg.languages.nix.enable {
                command = lib.getExe pkgs.localPackages.nib;
                args = [ "lsp" ];
                config.configuration.eval = {
                  binary = lib.getExe config.nix.package;
                  import-from-derivation = true;
                };
              };
              rust-analyzer = lib.mkIf cfg.languages.rust.enable { config.check.command = "clippy"; };
              typescript-go = lib.mkIf cfg.languages.typescript.enable {
                command = lib.getExe pkgs.typescript;
                args = [
                  "--lsp"
                  "--stdio"
                ];
                config =
                  lib.pipe
                    [ "typescript" "javascript" ]
                    [
                      (map (
                        l:
                        lib.nameValuePair l {
                          inlayHints = {
                            parameterNames = {
                              enabled = "all";
                              suppressWhenArgumentMatchesName = false;
                            };
                            parameterTypes.enabled = true;
                            variableTypes = {
                              enabled = true;
                              suppressWhenTypeMatchesName = false;
                            };
                            propertyDeclarationTypes.enabled = true;
                            functionLikeReturnTypes.enabled = true;
                            enumMemberValues.enabled = true;
                          };
                        }
                      ))
                      builtins.listToAttrs
                    ];
              };
            };
          };
        };
      };
    };
  };
}
