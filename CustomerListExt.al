pageextension 50128 CustomerListExt extends "Customer List"
{
    layout
    {
        addafter(Name)
        {
            field("First Transaction Date"; Rec."First Transaction Date")
            {
                ApplicationArea = All;
                ToolTip = 'Displays the date of the first transaction for the customer.';
            }
            field(DaysSinceLastSale; CalcDaysSinceLastSale())
            {
                ApplicationArea = All;
                Caption = 'Days Since Last Sale';
                ToolTip = 'Specifies the number of days since the last sale was made to the customer.';

                trigger OnDrillDown()
                var
                    CustLedgEntry: Record "Cust. Ledger Entry";
                begin
                    FilterCustLedgEntryToLastSale(CustLedgEntry);
                    Page.RunModal(0, CustLedgEntry);
                end;
            }
        }
    }


    local procedure CalcDaysSinceLastSale(): Integer
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
    begin
        if FilterCustLedgEntryToLastSale(CustLedgerEntry) then
            exit(WorkDate() - CustLedgerEntry."Posting Date");
    end;

    local procedure FilterCustLedgEntryToLastSale(var CustLedgerEntry: Record "Cust. Ledger Entry"): Boolean
    begin
        CustLedgerEntry.SetCurrentKey("Posting Date");
        CustLedgerEntry.SetRange("Customer No.", Rec."No.");
        CustLedgerEntry.SetFilter("Sales (LCY)", '>%1', 0);
        CustLedgerEntry.SetRange(Reversed, false);
        if CustLedgerEntry.FindLast() then begin
            CustLedgerEntry.SetRecFilter();
            exit(true);
        end;
    end;
}
