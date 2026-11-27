' Using sVB code to derive Egyptian fractions (unit fractions)
' By, Eng. M. Hamdy
N = 8
X = 1 / N
Start = Date.Now
For I = N + 1 To 100
   Y = 1 / I
   For J = 100 To I + 1 Step -1
      Z = Y + 1 / J
      If Z = X Then ' Sum of 2 fractions
         TW.WriteFormatted(
            "1/[1] = 1/[2] + 1/[3][4]",
            {N, I, J, Text.NewLine})
      ElseIf Z > X Then
         ExitLoop
      Else
         K = (N * I * J) / (I * J - N * (I + J))
         If K Mod 1 = 0 Then ' Sum of 3 fractions
            TW.WriteFormatted(
               "1/[1] = 1/[2] + 1/[3] + 1/[4][5]",
               {N, I, J, K, Text.NewLine})
         EndIf
      EndIf
   Next
Next
Period = Date.Now - Start
TW.WriteLine("Time = " & Period.TotalSeconds + " seconds")

