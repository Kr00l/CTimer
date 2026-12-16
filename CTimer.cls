VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
  Persistable = 0  'NotPersistable
  DataBindingBehavior = 0  'vbNone
  DataSourceBehavior  = 0  'vbNone
  MTSTransactionMode  = 0  'NotAnMTSObject
END
Attribute VB_Name = "CTimer"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = True
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
Option Explicit
#If (VBA7 = 0) Then
Private Enum LongPtr
[_]
End Enum
#End If
#If Win64 Then
Private Const NULL_PTR As LongPtr = 0
Private Const PTR_SIZE As Long = 8
#Else
Private Const NULL_PTR As Long = 0
Private Const PTR_SIZE As Long = 4
#End If
#If VBA7 Then
Private Declare PtrSafe Sub CopyMemory Lib "kernel32" Alias "RtlMoveMemory" (ByRef Destination As Any, ByRef Source As Any, ByVal Length As LongPtr)
Private Declare PtrSafe Function GetModuleHandle Lib "kernel32" Alias "GetModuleHandleW" (ByVal lpModuleName As LongPtr) As LongPtr
Private Declare PtrSafe Function GetProcAddress Lib "kernel32" (ByVal hModule As LongPtr, ByVal lpProcName As Any) As LongPtr
Private Declare PtrSafe Function VirtualAlloc Lib "kernel32" (ByVal lpAddress As LongPtr, ByVal dwSize As LongPtr, ByVal flAllocType As Long, ByVal flProtect As Long) As LongPtr
Private Declare PtrSafe Function VirtualFree Lib "kernel32" (ByVal lpAddress As LongPtr, ByVal dwSize As LongPtr, ByVal dwFreeType As Long) As Long
Private Declare PtrSafe Function GetTickCount Lib "kernel32" () As Long
Private Declare PtrSafe Function SetTimer Lib "user32" (ByVal hWnd As LongPtr, ByVal nIDEvent As LongPtr, ByVal uElapse As Long, ByVal lpTimerFunc As LongPtr) As LongPtr
Private Declare PtrSafe Function KillTimer Lib "user32" (ByVal hWnd As LongPtr, ByVal nIDEvent As LongPtr) As Long
#Else
Private Declare Sub CopyMemory Lib "kernel32" Alias "RtlMoveMemory" (ByRef Destination As Any, ByRef Source As Any, ByVal Length As Long)
Private Declare Function GetModuleHandle Lib "kernel32" Alias "GetModuleHandleW" (ByVal lpModuleName As Long) As Long
Private Declare Function GetProcAddress Lib "kernel32" (ByVal hModule As Long, ByVal lpProcName As Any) As Long
Private Declare Function VirtualAlloc Lib "kernel32" (ByVal lpAddress As Long, ByVal dwSize As Long, ByVal flAllocType As Long, ByVal flProtect As Long) As Long
Private Declare Function VirtualFree Lib "kernel32" (ByVal lpAddress As Long, ByVal dwSize As Long, ByVal dwFreeType As Long) As Long
Private Declare Function GetTickCount Lib "kernel32" () As Long
Private Declare Function SetTimer Lib "user32" (ByVal hWnd As Long, ByVal nIDEvent As Long, ByVal uElapse As Long, ByVal lpTimerFunc As Long) As Long
Private Declare Function KillTimer Lib "user32" (ByVal hWnd As Long, ByVal nIDEvent As Long) As Long
#End If
Private Const MEM_COMMIT_RESERVE As Long = &H3000
Private Const MEM_RELEASE As Long = &H8000&
Private Const PAGE_EXECUTE_READWRITE As Long = &H40
#If Win64 Then
Private Const CODE_SIZE As Long = 160
Private Const PATCH_OBJECTPOINTER As Long = 120
Private Const PATCH_KEY As Long = 128
Private Const PATCH_STARTTIME As Long = 136
Private Const PATCH_EBMODE As Long = 144
Private Const PATCH_KILLTIMER As Long = 152
#Else
Private Const CODE_SIZE As Long = 108
Private Const PATCH_OBJECTPOINTER As Long = 88
Private Const PATCH_KEY As Long = 92
Private Const PATCH_STARTTIME As Long = 96
Private Const PATCH_EBMODE As Long = 100
Private Const PATCH_KILLTIMER As Long = 104
#End If
Private ASMWrapper As LongPtr
Private ShadowObjectPointer As LongPtr
Private PropID As LongPtr
Private PropKey As String
Private PropInterval As Long

Private Sub Class_Initialize()
Dim ASM(0 To (CODE_SIZE - 1)) As Byte
#If Win64 Then
ASM(0) = &H48: ASM(1) = &H83: ASM(2) = &HEC: ASM(3) = &H38: ASM(4) = &H48
ASM(5) = &H89: ASM(6) = &H4C: ASM(7) = &H24: ASM(8) = &H20: ASM(9) = &H4C
ASM(10) = &H89: ASM(11) = &H44: ASM(12) = &H24: ASM(13) = &H28: ASM(14) = &H44
ASM(15) = &H89: ASM(16) = &H4C: ASM(17) = &H24: ASM(18) = &H30: ASM(19) = &H48
ASM(20) = &H8B: ASM(21) = &H5: ASM(22) = &H76: ASM(23) = &H0: ASM(24) = &H0
ASM(25) = &H0: ASM(26) = &H48: ASM(27) = &H85: ASM(28) = &HC0: ASM(29) = &H74
ASM(30) = &HB: ASM(31) = &HFF: ASM(32) = &HD0: ASM(33) = &H83: ASM(34) = &HF8
ASM(35) = &H2: ASM(36) = &H74: ASM(37) = &H4A: ASM(38) = &H85: ASM(39) = &HC0
ASM(40) = &H74: ASM(41) = &H2E: ASM(42) = &H48: ASM(43) = &H8B: ASM(44) = &HD
ASM(45) = &H47: ASM(46) = &H0: ASM(47) = &H0: ASM(48) = &H0: ASM(49) = &H48
ASM(50) = &H85: ASM(51) = &HC9: ASM(52) = &H74: ASM(53) = &H3A: ASM(54) = &H48
ASM(55) = &H8B: ASM(56) = &H15: ASM(57) = &H43: ASM(58) = &H0: ASM(59) = &H0
ASM(60) = &H0: ASM(61) = &H44: ASM(62) = &H8B: ASM(63) = &H44: ASM(64) = &H24
ASM(65) = &H30: ASM(66) = &H44: ASM(67) = &H2B: ASM(68) = &H5: ASM(69) = &H3F
ASM(70) = &H0: ASM(71) = &H0: ASM(72) = &H0: ASM(73) = &H4D: ASM(74) = &H69
ASM(75) = &HC0: ASM(76) = &H10: ASM(77) = &H27: ASM(78) = &H0: ASM(79) = &H0
ASM(80) = &H48: ASM(81) = &H8B: ASM(82) = &H1: ASM(83) = &HFF: ASM(84) = &H50
ASM(85) = &H38: ASM(86) = &HEB: ASM(87) = &H18: ASM(88) = &H48: ASM(89) = &H8B
ASM(90) = &H5: ASM(91) = &H39: ASM(92) = &H0: ASM(93) = &H0: ASM(94) = &H0
ASM(95) = &H48: ASM(96) = &H85: ASM(97) = &HC0: ASM(98) = &H74: ASM(99) = &HC
ASM(100) = &H48: ASM(101) = &H8B: ASM(102) = &H4C: ASM(103) = &H24: ASM(104) = &H20
ASM(105) = &H48: ASM(106) = &H8B: ASM(107) = &H54: ASM(108) = &H24: ASM(109) = &H28
ASM(110) = &HFF: ASM(111) = &HD0: ASM(112) = &H48: ASM(113) = &H83: ASM(114) = &HC4
ASM(115) = &H38: ASM(116) = &HC3: ASM(117) = &H90: ASM(118) = &H90: ASM(119) = &H90
ASM(120) = &H0: ASM(121) = &H0: ASM(122) = &H0: ASM(123) = &H0: ASM(124) = &H0
ASM(125) = &H0: ASM(126) = &H0: ASM(127) = &H0: ASM(128) = &H0: ASM(129) = &H0
ASM(130) = &H0: ASM(131) = &H0: ASM(132) = &H0: ASM(133) = &H0: ASM(134) = &H0
ASM(135) = &H0: ASM(136) = &H0: ASM(137) = &H0: ASM(138) = &H0: ASM(139) = &H0
ASM(140) = &H90: ASM(141) = &H90: ASM(142) = &H90: ASM(143) = &H90: ASM(144) = &H0
ASM(145) = &H0: ASM(146) = &H0: ASM(147) = &H0: ASM(148) = &H0: ASM(149) = &H0
ASM(150) = &H0: ASM(151) = &H0: ASM(152) = &H0: ASM(153) = &H0: ASM(154) = &H0
ASM(155) = &H0: ASM(156) = &H0: ASM(157) = &H0: ASM(158) = &H0: ASM(159) = &H0
#Else
ASM(0) = &H53: ASM(1) = &HE8: ASM(2) = &H0: ASM(3) = &H0: ASM(4) = &H0
ASM(5) = &H0: ASM(6) = &H5B: ASM(7) = &H8B: ASM(8) = &H43: ASM(9) = &H5E
ASM(10) = &H85: ASM(11) = &HC0: ASM(12) = &H74: ASM(13) = &HB: ASM(14) = &HFF
ASM(15) = &HD0: ASM(16) = &H83: ASM(17) = &HF8: ASM(18) = &H2: ASM(19) = &H74
ASM(20) = &H3F: ASM(21) = &H85: ASM(22) = &HC0: ASM(23) = &H74: ASM(24) = &H25
ASM(25) = &H8B: ASM(26) = &H4B: ASM(27) = &H52: ASM(28) = &H85: ASM(29) = &HC9
ASM(30) = &H74: ASM(31) = &H34: ASM(32) = &H8B: ASM(33) = &H44: ASM(34) = &H24
ASM(35) = &H14: ASM(36) = &H2B: ASM(37) = &H43: ASM(38) = &H5A: ASM(39) = &HB9
ASM(40) = &H10: ASM(41) = &H27: ASM(42) = &H0: ASM(43) = &H0: ASM(44) = &HF7
ASM(45) = &HE1: ASM(46) = &H52: ASM(47) = &H50: ASM(48) = &HFF: ASM(49) = &H73
ASM(50) = &H56: ASM(51) = &H8B: ASM(52) = &H4B: ASM(53) = &H52: ASM(54) = &H51
ASM(55) = &H8B: ASM(56) = &H1: ASM(57) = &HFF: ASM(58) = &H50: ASM(59) = &H1C
ASM(60) = &HEB: ASM(61) = &H16: ASM(62) = &HFF: ASM(63) = &H74: ASM(64) = &H24
ASM(65) = &H10: ASM(66) = &HFF: ASM(67) = &H74: ASM(68) = &H24: ASM(69) = &HC
ASM(70) = &H8B: ASM(71) = &H43: ASM(72) = &H62: ASM(73) = &H85: ASM(74) = &HC0
ASM(75) = &H74: ASM(76) = &H4: ASM(77) = &HFF: ASM(78) = &HD0: ASM(79) = &HEB
ASM(80) = &H3: ASM(81) = &H83: ASM(82) = &HC4: ASM(83) = &H8: ASM(84) = &H5B
ASM(85) = &HC2: ASM(86) = &H10: ASM(87) = &H0: ASM(88) = &H0: ASM(89) = &H0
ASM(90) = &H0: ASM(91) = &H0: ASM(92) = &H0: ASM(93) = &H0: ASM(94) = &H0
ASM(95) = &H0: ASM(96) = &H0: ASM(97) = &H0: ASM(98) = &H0: ASM(99) = &H0
ASM(100) = &H0: ASM(101) = &H0: ASM(102) = &H0: ASM(103) = &H0: ASM(104) = &H0
ASM(105) = &H0: ASM(106) = &H0: ASM(107) = &H0
#End If
ASMWrapper = VirtualAlloc(0, CODE_SIZE, MEM_COMMIT_RESERVE, PAGE_EXECUTE_READWRITE)
If ASMWrapper <> NULL_PTR Then
    CopyMemory ByVal ASMWrapper, ASM(0), CODE_SIZE
    If InIDE() = True Then
        Dim EbModeAddress As LongPtr, KillTimerAddress As LongPtr
        #If (VBA7 = 0) Then
        If GetModuleHandle(StrPtr("vb6.exe")) = &H400000 Then
            Dim hMod As LongPtr
            hMod = GetModuleHandle(StrPtr("vba6.dll"))
            If hMod <> NULL_PTR Then EbModeAddress = GetProcAddress(hMod, "EbMode")
            hMod = GetModuleHandle(StrPtr("user32.dll"))
            If hMod <> NULL_PTR Then KillTimerAddress = GetProcAddress(hMod, "KillTimer")
        End If
        #End If
        If EbModeAddress <> NULL_PTR And KillTimerAddress <> NULL_PTR Then
            CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_EBMODE), EbModeAddress, PTR_SIZE
            CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_KILLTIMER), KillTimerAddress, PTR_SIZE
        End If
    End If
End If
End Sub

Private Sub Class_Terminate()
If PropID <> 0 Then Me.Terminate
If ASMWrapper <> NULL_PTR Then VirtualFree ByVal ASMWrapper, 0, MEM_RELEASE
End Sub

Public Function Create(ByVal Owner As ITimer, Optional ByVal Key As String) As Boolean
Attribute Create.VB_Description = "Creates a new timer."
If PropID <> 0 Then Err.Raise 5, "CTimer", "Timer already created"
If Owner Is Nothing Then Err.Raise 380, "CTimer", "Required argument is missing"
ShadowObjectPointer = ObjPtr(Owner)
PropKey = Key
Call CreateTimer
Create = (PropID <> 0)
End Function

Public Function Terminate() As Boolean
Attribute Terminate.VB_Description = "Terminates the current timer."
If PropID = 0 Then Err.Raise 5, "CTimer", "Timer must be created before it can be used"
Call DestroyTimer
ShadowObjectPointer = NULL_PTR
PropKey = vbNullString
Terminate = (PropID = 0)
End Function

Public Property Get Interval() As Long
Attribute Interval.VB_Description = "Returns/sets the number of milliseconds between calls to a timer event."
Interval = PropInterval
End Property

Public Property Let Interval(ByVal Value As Long)
If Value < 0 Then Err.Raise 380
PropInterval = Value
Call DestroyTimer
Call CreateTimer
End Property

#If VBA7 Then
Public Property Get ID() As LongPtr
Attribute ID.VB_Description = "Returns an internal identification of a timer."
Attribute ID.VB_UserMemId = 0
#Else
Public Property Get ID() As Long
Attribute ID.VB_Description = "Returns an internal identification of a timer."
Attribute ID.VB_UserMemId = 0
#End If
ID = PropID
End Property

Private Sub CreateTimer()
If PropID <> 0 Or ASMWrapper = NULL_PTR Then Exit Sub
If ShadowObjectPointer <> NULL_PTR And PropInterval > 0 Then
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_OBJECTPOINTER), ShadowObjectPointer, PTR_SIZE
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_KEY), StrPtr(PropKey), PTR_SIZE
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_STARTTIME), GetTickCount(), 4
    PropID = SetTimer(NULL_PTR, 0, PropInterval, ASMWrapper)
End If
End Sub

Private Sub DestroyTimer()
If PropID = 0 Then Exit Sub
KillTimer NULL_PTR, PropID
PropID = 0
End Sub

#If VBA7 Then
Private Function UnsignedAdd(ByVal Start As LongPtr, ByVal Incr As LongPtr) As LongPtr
#Else
Private Function UnsignedAdd(ByVal Start As Long, ByVal Incr As Long) As Long
#End If
#If Win64 Then
UnsignedAdd = ((Start Xor &H8000000000000000^) + Incr) Xor &H8000000000000000^
#Else
UnsignedAdd = ((Start Xor &H80000000) + Incr) Xor &H80000000
#End If
End Function

Private Function InIDE(Optional ByRef B As Boolean = True) As Boolean
If B = True Then Debug.Assert Not InIDE(InIDE) Else B = True
End Function
