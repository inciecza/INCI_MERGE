codeunit 70805 "Report Layout Upgrade_Inc"
{
    Subtype = Upgrade;

    trigger OnUpgradePerCompany()
    begin
        SetDefaultLayouts();
    end;

    procedure SetDefaultLayouts()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
    begin
        // Etiket sayesinde bir kez çalışır; kullanıcının sonradan yaptığı layout seçimi ezilmez.
        if UpgradeTag.HasUpgradeTag(DetailedVATListTagTok) then
            exit;

        SetDefaultLayout(Report::"Detailed VAT List-B2F", 'DetailedVATListInc');
        UpgradeTag.SetUpgradeTag(DetailedVATListTagTok);
    end;

    local procedure SetDefaultLayout(ReportId: Integer; LayoutName: Text[250])
    var
        TenantReportLayoutSelection: Record "Tenant Report Layout Selection";
        AppInfo: ModuleInfo;
        EmptyUserId: Guid;
        Exists: Boolean;
    begin
        NavApp.GetCurrentModuleInfo(AppInfo);

        // Boş "User ID" seçimi tüm kullanıcılar için geçerli kılar.
        Exists := TenantReportLayoutSelection.Get(ReportId, CompanyName(), EmptyUserId);
        TenantReportLayoutSelection."Report ID" := ReportId;
        TenantReportLayoutSelection."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(TenantReportLayoutSelection."Company Name"));
        TenantReportLayoutSelection."User ID" := EmptyUserId;
        TenantReportLayoutSelection."Layout Name" := LayoutName;
        TenantReportLayoutSelection."App ID" := AppInfo.Id();

        if Exists then
            TenantReportLayoutSelection.Modify(true)
        else
            TenantReportLayoutSelection.Insert(true);
    end;

    var
        DetailedVATListTagTok: Label 'INC-70850598-DetailedVATListLayout-20261226', Locked = true;
}
