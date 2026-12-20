_Title "Logos 1.0"

Type Record
    Title As String
    Note As String
    Icon As String
    Address As String
End Type

Type Table
    Records(100) As Record
    Used As Long
    Count As Long
End Type

Dim Shared MyTable As Table
Dim Shared MySample As Record
Dim Shared gap&

gap% = 4

ReadSample
InitTable

ShowStatus

Print: Print "Bye!": Print
End

Function CLEAN$ (S$)
    CLEAN$ = UCase$(TRIM$(S$))
End Function

Function TRIM$ (S$)
    TRIM$ = LTrim$(RTrim$(S$))
End Function

Function AddRecord& (title$)
    Dim rec As Record
    rec.Title$ = title$
    rec.Note$ = ""
    rec.Icon$ = ""
    rec.Address$ = ""
    ResizeTable
    n& = GetRecordUsedCount&
    MyTable.Records(n&) = rec
    AddRecord& = n&
    Print "Added Record : "; n&
End Function

Sub GetRecord (index&, rec As Record)
    rec = MyTable.Records(index&)
End Sub

Function GetRecordUsedCount& ()
    GetRecordUsedCount& = MyTable.Used
End Function

Function GetRecordFreeCount& ()
    GetRecordFreeCount& = MyTable.Count - MyTable.Used
End Function

Function GetTableSize& ()
    GetTableSize& = MyTable.Count
End Function

Sub ResizeTable ()
    n& = GetRecordFreeCount&
End Sub

Sub ShowTableUsage ()
    size& = MyTable.Count&
    used& = MyTable.Used&
    free& = (size& - free&)
    Print "Size : "; size&
    Print "Used : "; used&
    Print "Free : "; free&
End Sub

Sub ShowRecord (rec As Record)
    Print "Title   : "; rec.Title
    Print "Note    : "; rec.Note
    Print "Icon    : "; rec.Icon
    Print "Address : "; rec.Address
End Sub

Sub ShowRecordSample ()
    ShowRecord MySample
End Sub

Sub ShowStatus ()
    Cls
    Print "Table Usage": Print
    ShowTableUsage
    Print
    Print "Sample Record": Print
    ShowRecordSample
End Sub

Sub Repl ()
    Do
        Print
        Print "Enter Logos Command"
        Input "> "; C$

        C$ = CLEAN$(C$)
        Print
        Print "=> "; C$
        Print

        Select Case C$
        Case "EXIT": Case "QUIT": Exit Do
            Case "STATUS": ShowStatus
        End Select

    Loop
End Sub

Sub Indent ()
    Locate , gap%
End Sub

Sub InitTable ()
    MyTable.Count = 100
    MyTable.Used = 0
End Sub

Sub ReadSample ()
    Read A$: MySample.Title = A$
    Read A$: MySample.Note = A$
    Read A$: MySample.Icon = A$
    Read A$: MySample.Address = A$
End Sub

Data "Sample Record"
Data "Your Notes Here..."
Data "https://example.com/favicon.ico"
Data "https://example.com"


