_TITLE "Shopping"

CLS

DO
  LINEFEED
  SAY "Shopping Menu"
  MenuMain
  A$ = PROMPT$
  SELECT CASE A$
  CASE "1" : Menu1
  CASE "2" : Menu2
  CASE "3" : Menu3
  CASE "4" : Menu4
  CASE "5" : Menu5
  CASE "6" : Menu6
  CASE "7" : Menu7
  CASE "8" : Menu8
  CASE "9" : Menu9
  CASE "0" : REPL
  CASE "W" : MenuW
  CASE "X" : DONE
  END SELECT
LOOP

SUB DONE()
  CLS : SAY "Bye!": END
END SUB

SUB LINEFEED()
  PRINT
END SUB

SUB SAY(S$)
  LOCATE , 4
  PRINT S$
END SUB

FUNCTION PROMPT$()
  LINEFEED
  LOCATE , 4 :  INPUT S$
  S$ = LTRIM$(RTRIM$(S$))
  PROMPT$ = UCASE$(S$)
END FUNCTION

SUB Menu1()
CLS : LINEFEED
SAY "# Other Errands" ' Menu #1
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB Menu2()
CLS : LINEFEED
SAY "# Banking" ' Menu #2
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB Menu3()
CLS : LINEFEED
SAY "# Rx" ' Menu #3
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB Menu4()
CLS : LINEFEED
SAY "# Auto Supply & Sporting" ' Menu #4
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB Menu5()
CLS : LINEFEED
SAY "# Office & Tech Toys" ' Menu #5
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB Menu6()
CLS : LINEFEED
SAY "# Pet Supplies" ' Menu #6
LINEFEED
SAY "- 1 x Cat Litter"
K$ = GETCH$
END SUB

SUB Menu7()
CLS : LINEFEED
SAY "# Groceries" ' Menu #7
LINEFEED
SAY "- 2 x Hot Dogs"
SAY "- 2 x 24pk Cokes"
SAY "- 1 x Cat Litter"
SAY "- 1 x Paper Towels"
K$ = GETCH$
END SUB

SUB Menu8()
CLS : LINEFEED
SAY "# Vet" ' Menu #8
LINEFEED
SAY "- Biannual Checkup"
SAY "- Bravecto Flea Meds"
K$ = GETCH$
END SUB

SUB Menu9()
CLS : LINEFEED
SAY "# Online" ' Menu #9
LINEFEED
SAY "- (pending)"
K$ = GETCH$
END SUB

SUB MenuW()
CLS : LINEFEED
SAY "# Wish List" ' Menu #W
LINEFEED
SAY "- 2-GB NVMe"
SAY "- Wool Socks"
SAY "- Crew Socks"
SAY "- Sweat Pants"
K$ = GETCH$
END SUB

SUB MenuMain()
  RESTORE Category
  LINEFEED
  DO
    READ A$ : SAY A$
  LOOP UNTIL A$ = ""
END SUB

Category:
DATA "(1) Other Errands"
DATA "(2) Banking"
DATA "(3) Rx"
DATA "(4) Auto Supply & Sporting"
DATA "(5) Office & Tech Toys"
DATA "(6) Pet Supplies"
DATA "(7) Groceries"
DATA "(8) Vet"
DATA "(9) Online"
DATA "(0) Enter REPL"
DATA "(W) Wish List"
DATA "(X) Exit"
DATA ""

SUB REPL()
  SAY "Incomplete Feature"
  SAY "Press Any Key ..."
  C$ = GETCH$
  CLS
END SUB

FUNCTION GETCH$()
  DO
    K$ = INKEY$
    IF (K$ <> "") THEN
       GETCH$ = K$
       EXIT FUNCTION
    END IF
  LOOP
END FUNCTION


