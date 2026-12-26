codeunit 70804 "Report Layout Install_Inc"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        ReportLayoutUpgrade: Codeunit "Report Layout Upgrade_Inc";
    begin
        ReportLayoutUpgrade.SetDefaultLayouts();
    end;
}
