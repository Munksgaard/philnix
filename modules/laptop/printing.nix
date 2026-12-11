{ pkgs, ... }:

let
  # IPP Everywhere PPD for the office Brother, generated once with
  # `lpadmin -m everywhere` and vendored, so cups doesn't need to reach the
  # printer when it starts. It sends image/urf: the printer advertises
  # image/pwg-raster too, but rejects it with document-format-error, so the
  # generic cups-filters pwgrast PPD doesn't work.
  brotherPpd = pkgs.runCommand "brother-dcp-l2627dw-ppd" { } ''
    install -Dm644 ${./brother-dcp-l2627dw.ppd} \
      $out/share/cups/model/brother-dcp-l2627dw.ppd
  '';
in
{
  services.printing = {
    enable = true;
    drivers = [ brotherPpd ];
    # Defaults to on when avahi is enabled; we declare our printers explicitly
    # and don't want auto-created duplicate queues.
    browsed.enable = false;
  };

  # mDNS, so printers can be addressed by their `.local` hostname instead of a
  # DHCP-assigned IP that drifts.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  hardware.printers.ensurePrinters = [{
    name = "Brother_DCP-L2627DW";
    description = "Brother DCP-L2627DW";
    # Only reachable on the company wifi; jobs sent elsewhere wait in the
    # queue until the printer can be resolved again.
    location = "Office";
    deviceUri = "ipp://BRW4C2338AB8D4F.local/ipp/print";
    # Don't use `model = "everywhere"`: that queries the printer from cups'
    # postStart, so cups fails to start whenever the printer is unreachable
    # (e.g. not on the company wifi).
    model = "brother-dcp-l2627dw.ppd";
    ppdOptions = {
      PageSize = "A4";
    };
  }];
}
