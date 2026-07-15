pageextension 50150 FinanceRoleCenterExt extends "Business Manager Role Center"
{
    layout
    {
        addlast(RoleCenter)
        {
            part(FinanceCuePart; "Finance General Cue Page")
            {
                ApplicationArea = All;
            }
        }
    }
}
