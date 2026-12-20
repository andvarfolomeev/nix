{
  ...
}:
{
  programs.chromium.enable = true;
  programs.chromium.extensions = [
    "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite
    "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
    "enamippconapkdmgfgjchkhakpfinmaj" # DeArrow
    "nomnklagbgmgghhjidfhnoelnjfndfpd" # CanvasBlocker
    "njdfdhgcmkocbgbhcioffdbicglldapd" # LocalCDN
  ];

  xdg.configFile."chromium/policies/managed/policy.json".text = builtins.toJSON {
    VerticalTabsAllowed = true;
    TabStripPosition = "side";
    BlockThirdPartyCookies = true;
    DefaultCookiesSetting = 4;
    PasswordManagerEnabled = false;
    SafeBrowsingEnabled = false;
    MetricsReportingEnabled = false;
    SpellCheckServiceEnabled = false;
    TranslateEnabled = false;
    AutofillAddressEnabled = false;
    AutofillCreditCardEnabled = false;
    SearchSuggestEnabled = false;
  };
}
