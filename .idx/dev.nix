# To learn more about how to use Nix to configure your environment
# see: https://developers.google.com/idx/guides/customize-idx-env
{ pkgs, ... }: {
  # Which nixpkgs channel to use.
  channel = "stable-23.11"; # or "unstable"

  # Use https://search.nixos.org/packages to find packages
  packages = [
    (pkgs.php83.buildEnv {
      extensions = ({ enabled, all }: enabled ++ [
        all.pdo_mysql
        all.mysqli
        all.gd
        all.curl
        all.dom
        all.mbstring
        all.zip
        all.fileinfo
        all.tokenizer
        all.openssl
        all.gmp
        all.xdebug
      ]);
      # 2. Inject php.ini settings for Xdebug
      extraConfig = ''
        xdebug.mode=debug
        xdebug.start_with_request=yes
        xdebug.client_port=9003
        xdebug.log_level=0
        memory_limit=512M
      '';
    })
    pkgs.php83Packages.composer
    pkgs.nodejs_20
    pkgs.unzip
    pkgs.git
    pkgs.mysql80
    pkgs.procps
  ];

  # Sets environment variables in the workspace
  env = {
    # Allow composer to use as much memory as needed
    COMPOSER_MEMORY_LIMIT = "-1";
  };

  services.mysql = {
    enable = true;
    # MySQL will run on default port 3306
  };

  idx = {
    # Search for the extensions you want on https://open-vsx.org/ and use "publisher.id"
    extensions = [
      "mtxr.sqltools"
      "mtxr.sqltools-driver-mysql"
      "mhutchie.git-graph"
      "bmewburn.vscode-intelephense-client"
      "xdebug.php-debug"
      #"dbcode.dbcode" # an alternative to sqltools
      "onlyutkarsh.git-config-user-profiles"
    ];

    # Enable previews and configure the web server
    previews = {
      enable = true;
      previews = {
        web = {
          # Flarum's public folder is the web root
          command = ["php" "-S" "0.0.0.0:$PORT" "-t" "public"];
          manager = "web";
        };
      };
    };

    # Workspace lifecycle hooks
    workspace = {
      # Runs when a workspace is first created
      onCreate = {       
        # Open the readme and config so users know what to do
        default.openFiles = [
          "README.md"
        ];
      };
      
      # Runs when the workspace is (re)started
      onStart = {
        start-scheduler = "bash scripts/scheduler.sh"; 
      };
    };
  };
}