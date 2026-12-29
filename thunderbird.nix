{
  config,
  lib,
  pkgs,
  isNixOS,
  localAccounts,
  ...
}:

let
  icloudCalendars = [
    {
      id = "0ae28909-11c3-4382-ab56-bc678df7c88a";
      name = "Calendar";
      color = "#1D9BF6";
      path = "7F89736E-F417-42A4-8F10-662BE71B6A50";
    }
    {
      id = "0c775dbe-7c86-47ee-9b39-41475355c604";
      name = "Home";
      color = "#1D9BF6";
      path = "M2CD-1-1-090A9969-D45F-4F0F-A676-1D588BBE6340";
    }
    {
      id = "227cbb64-1b91-44d9-9a64-c872d2527c5d";
      name = "Family";
      color = "#FEC309";
      path = "235e4eba-1693-4de1-ac8d-a4a0ae9e5c8e";
    }
    {
      id = "3074768c-8dce-45d2-b68c-bf069225ed5f";
      name = "Work";
      color = "#56D72B";
      path = "M2CD-2-1-BDE34B8B-FC38-4134-99E1-5DD1BAD93623";
    }
    {
      id = "4dc88250-4084-49b0-a9f8-8f22dc8acef1";
      name = "No Category";
      color = "#808080";
      path = "502BEF48-30FB-4374-B40F-89339ED1D7D7";
    }
    {
      id = "cfdeb841-e563-49b2-8559-9f9df2484e26";
      name = "Reminders ⚠️";
      color = "#B14BC9";
      path = "1b6ef10f-e7c9-455c-972a-2b34d5e8ad62";
    }
  ];

  caldavPrefs = builtins.listToAttrs (
    lib.concatMap (
      cal:
      let
        prefix = "calendar.registry.${cal.id}";
      in
      [
        {
          name = "${prefix}.calendar-main-in-composite";
          value = true;
        }
        {
          name = "${prefix}.color";
          value = cal.color;
        }
        {
          name = "${prefix}.disabled";
          value = false;
        }
        {
          name = "${prefix}.name";
          value = cal.name;
        }
        {
          name = "${prefix}.readOnly";
          value = false;
        }
        {
          name = "${prefix}.type";
          value = "caldav";
        }
        {
          name = "${prefix}.uri";
          value = "${localAccounts.icloud.caldavBaseUri}/${cal.path}/";
        }
        {
          name = "${prefix}.username";
          value = localAccounts.icloud.caldavUserName;
        }
      ]
    ) icloudCalendars
  );

  icloudId = builtins.hashString "sha256" "icloud";
  earthlinkId = builtins.hashString "sha256" "earthlink";
in
{
  programs.thunderbird = {
    enable = true;
    # On NixOS, Thunderbird is already installed system-wide via nixos-config (`plasma.nix`)
    package = lib.mkIf isNixOS (pkgs.runCommand "thunderbird-dummy" { } "mkdir -p $out");

    profiles.default = {
      isDefault = true;
      settings = {
        # External GnuPG & privacy defaults
        "mail.openpgp.allow_external_gnupg" = true;
        "mail.phishing.detection.enabled" = true;
        "privacy.donottrackheader.enabled" = true;

        # iCloud CardDAV address book (`abook-1.sqlite`)
        "ldap_2.servers.card.carddav.url" = localAccounts.icloud.carddavUrl;
        "ldap_2.servers.card.carddav.username" = localAccounts.icloud.caldavUserName;
        "ldap_2.servers.card.description" = "card";
        "ldap_2.servers.card.dirType" = 102;
        "ldap_2.servers.card.filename" = "abook-1.sqlite";

        # Keep iCloud as the top/default account, followed by EarthLink and Matrix chat (`account6`)
        "mail.accountmanager.defaultaccount" = lib.mkForce "account_${icloudId}";
        "mail.accountmanager.accounts" = lib.mkForce "account_${icloudId},account_${earthlinkId},account6";

        # Built-in Thunderbird Matrix chat account (`prpl-matrix`)
        # Note: `options.accessToken` and `options.deviceId` stay in mutable `prefs.js` (not Git)
        "messenger.account.account1.alias" = "Crayon";
        "messenger.account.account1.autoLogin" = true;
        "messenger.account.account1.name" = localAccounts.matrix.userName;
        "messenger.account.account1.options.userId" = localAccounts.matrix.userName;
        "messenger.account.account1.prpl" = "prpl-matrix";
        "messenger.options.messagesStyle.variant" = "Dark";
        "mail.account.account6.server" = "server9";
        "mail.server.server9.hostname" = "prpl-matrix";
        "mail.server.server9.imAccount" = "account1";
        "mail.server.server9.type" = "im";
        "mail.server.server9.userName" = localAccounts.matrix.userName;
      }
      // caldavPrefs;
    };
  };

  # Keep Thunderbird's profile registry and user.js in XDG ~/.config/thunderbird/
  xdg.configFile."thunderbird/profiles.ini".text = ''
    [General]
    StartWithLastProfile=1
    Version=2

    [Profile0]
    Name=default
    IsRelative=1
    Path=default
    Default=1
  '';

  xdg.configFile."thunderbird/default/user.js".source =
    config.home.file.".thunderbird/default/user.js".source;

  # Remove legacy ~/.thunderbird directory after activation so only ~/.config/thunderbird remains
  home.activation.cleanLegacyThunderbird = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    rm -rf "$HOME/.thunderbird"
  '';

  accounts.email.accounts = {
    icloud = {
      primary = true;
      inherit (localAccounts.icloud) realName address;
      userName = localAccounts.icloud.imapUserName;

      imap = {
        host = "imap.mail." + "me.com";
        port = 993;
        tls.enable = true;
      };
      smtp = {
        host = "smtp.mail." + "me.com";
        port = 587;
        tls = {
          enable = true;
          useStartTls = true;
        };
      };

      folders = {
        drafts = "Drafts";
        sent = "Sent";
        templates = "Templates";
        trash = "Deleted Messages";
      };

      thunderbird = {
        enable = true;
        profiles = [ "default" ];
        settings = id: {
          "mail.server.server_${id}.authMethod" = 3;
          "mail.server.server_${id}.trash_folder_name" = "Deleted Messages";
          "mail.smtpserver.smtp_${id}.authMethod" = 3;
          "mail.smtpserver.smtp_${id}.username" = localAccounts.icloud.smtpUserName;
          "mail.identity.id_${id}.reply_on_top" = 1;
          "mail.identity.id_${id}.is_gnupg_key_id" = true;
        };
      };
    };

    earthlink = {
      inherit (localAccounts.earthlink) realName address userName;

      imap = {
        host = "imap.earthlink.net";
        port = 993;
        tls.enable = true;
      };
      smtp = {
        host = "smtpauth.earthlink.net";
        port = 587;
        tls = {
          enable = true;
          useStartTls = true;
        };
      };

      folders = {
        drafts = "Drafts";
        sent = "Sent";
        templates = "Templates";
        trash = "Trash";
      };

      thunderbird = {
        enable = true;
        profiles = [ "default" ];
        settings = id: {
          "mail.server.server_${id}.authMethod" = 4;
          "mail.smtpserver.smtp_${id}.authMethod" = 3;
          "mail.identity.id_${id}.reply_on_top" = 1;
          "mail.identity.id_${id}.sig_bottom" = true;
        };
      };
    };
  };
}
