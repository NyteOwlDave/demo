_TITLE "Logos 1.0"

' This is outdated
' Latest is QB64 Phoenix Version

TYPE Record
    Title AS STRING
    Note AS STRING
    Icon AS STRING
    Address AS STRING
END TYPE

TYPE Table
    Records(100) AS Record
    Used AS LONG
    Count AS LONG
END TYPE

DIM SHARED MyTable AS Table
DIM SHARED MySample AS Record

READ A$: MySample.Title = A$
READ A$: MySample.Note = A$
READ A$: MySample.Icon = A$
READ A$: MySample.Address = A$

MyTable.Count = 100
MyTable.Used = 0

ShowStatus

PRINT: PRINT "Bye!": PRINT
END

FUNCTION CLEAN$ (S$)
    CLEAN$ = UCASE$(TRIM$(S$))
END FUNCTION

FUNCTION TRIM$ (S$)
    TRIM$ = LTRIM$(RTRIM$(S$))
END FUNCTION

FUNCTION AddRecord& (title$)
    DIM rec AS Record
    rec.Title$ = title$
    rec.Note$ = ""
    rec.Icon$ = ""
    rec.Address$ = ""
    ResizeTable
    n& = GetRecordUsedCount&
    MyTable.Records(n&) = rec
    AddRecord& = n&
    PRINT "Added Record : "; n&
END FUNCTION

SUB GetRecord (index&, rec AS Record)
    rec = MyTable.Records(index&)
END SUB

FUNCTION GetRecordUsedCount& ()
    GetRecordUsedCount& = MyTable.Used
END FUNCTION

FUNCTION GetRecordFreeCount& ()
    GetRecordFreeCount& = MyTable.Count - MyTable.Used
END FUNCTION

FUNCTION GetTableSize& ()
    GetTableSize& = MyTable.Count
END FUNCTION

SUB ResizeTable ()
    n& = GetRecordFreeCount&
END SUB

SUB ShowTableUsage ()
    size& = MyTable.Count&
    used& = MyTable.Used&
    free& = (size& - free&)
    PRINT "Size : "; size&
    PRINT "Used : "; used&
    PRINT "Free : "; free&
END SUB

SUB ShowRecord (rec AS Record)
    PRINT "Title   : "; rec.Title
    PRINT "Note    : "; rec.Note
    PRINT "Icon    : "; rec.Icon
    PRINT "Address : "; rec.Address
END SUB

SUB ShowRecordSample ()
    ShowRecord MySample
END SUB

SUB ShowStatus ()
    CLS
    PRINT "Table Usage": PRINT
    ShowTableUsage
    PRINT
    PRINT "Sample Record": PRINT
    ShowRecordSample
END SUB

SUB Repl ()
    DO
        PRINT
        PRINT "Enter Logos Command"
        INPUT "> "; C$

        C$ = CLEAN$(C$)
        PRINT
        PRINT "=> "; C$
        PRINT

        SELECT CASE C$
        CASE "EXIT": CASE "QUIT": EXIT DO
            CASE "STATUS": ShowStatus
        END SELECT

    LOOP
END SUB


DATA "Sample Record"
DATA "Your Notes Here..."
DATA "https://example.com/favicon.ico"
DATA "https://example.com"


