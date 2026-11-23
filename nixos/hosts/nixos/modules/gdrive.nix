{ config, pkgs, lib, ...}:
{

	systemd.user.services.rclone-gdrive = {
	  description = "Mount Google Drive (rclone)";
	  after = [ "network-online.target" ];
	  wantedBy = [ "default.target" ];
	  path = [ "/run/wrappers" ];  # để rclone tìm thấy fusermount
	  serviceConfig = {
	    Type = "notify";
	    ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/GoogleDrive";
	    ExecStart = ''
	      ${pkgs.rclone}/bin/rclone mount gdrive: %h/GoogleDrive \
		--vfs-cache-mode full \
		--dir-cache-time 72h
	    '';
	    ExecStop = "/run/wrappers/bin/fusermount -u %h/GoogleDrive";
	    Restart = "on-failure";
	    RestartSec = "10s";
	  };
	};

}
