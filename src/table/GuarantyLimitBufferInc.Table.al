table 70805 "Guaranty Limit Buffer_Inc"
{
    Caption = 'Guaranty Limit Buffer', locked = true;
    DataClassification = ToBeClassified;
    TableType = Temporary;

    fields
    {
        field(1; Section; Integer)
        {
            Caption = 'Section', locked = true;
        }
        field(2; "Bank Code"; Code[3])
        {
            Caption = 'Bank Code', locked = true;
        }
        field(3; "Guaranty Type"; Code[20])
        {
            Caption = 'Guaranty Type', locked = true;
        }
        field(4; "Row Level"; Integer)
        {
            Caption = 'Row Level', locked = true;
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description', locked = true;
        }
        field(10; "Bank Name"; Text[50])
        {
            Caption = 'Bank Name', locked = true;
        }
        field(11; "Type Name"; Text[100])
        {
            Caption = 'Type Name', locked = true;
        }
        field(20; "Total Limit"; Decimal)
        {
            Caption = 'Total Limit', locked = true;
        }
        field(21; "Cash Limit"; Decimal)
        {
            Caption = 'Cash Limit', locked = true;
        }
        field(22; "Non-Cash Limit"; Decimal)
        {
            Caption = 'Non-Cash Limit', locked = true;
        }
        field(23; "Used Cash Credit"; Decimal)
        {
            Caption = 'Used Cash Credit', locked = true;
        }
        field(24; "Used Non-Cash Credit"; Decimal)
        {
            Caption = 'Used Non-Cash Credit', locked = true;
        }
        field(25; "Total Remaining Limit"; Decimal)
        {
            Caption = 'Total Remaining Limit', locked = true;
        }
        field(26; "Cash Remaining Limit"; Decimal)
        {
            Caption = 'Cash Remaining Limit', locked = true;
        }
        field(27; "Non-Cash Remaining Limit"; Decimal)
        {
            Caption = 'Non-Cash Remaining Limit', locked = true;
        }
    }
    keys
    {
        key(PK; Section, "Bank Code", "Guaranty Type", "Row Level", Description)
        {
            Clustered = true;
        }
    }
}
