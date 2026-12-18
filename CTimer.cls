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
Private Const CODE_SIZE As Long = 192
Private Const PATCH_OBJECTPOINTER As Long = 144
Private Const PATCH_KEY As Long = 152
Private Const PATCH_LASTTIME As Long = 160
Private Const PATCH_ELAPSEDTIME As Long = 168
Private Const PATCH_EBMODE As Long = 176
Private Const PATCH_KILLTIMER As Long = 184
#Else
Private Const CODE_SIZE As Long = 180
Private Const PATCH_OBJECTPOINTER As Long = 152
Private Const PATCH_KEY As Long = 156
Private Const PATCH_LASTTIME As Long = 160
Private Const PATCH_ELAPSEDTIME As Long = 164
Private Const PATCH_EBMODE As Long = 172
Private Const PATCH_KILLTIMER As Long = 176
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
ASM(20) = &H8B: ASM(21) = &H5: ASM(22) = &H96: ASM(23) = &H0: ASM(24) = &H0
ASM(25) = &H0: ASM(26) = &H48: ASM(27) = &H85: ASM(28) = &HC0: ASM(29) = &H74
ASM(30) = &HB: ASM(31) = &HFF: ASM(32) = &HD0: ASM(33) = &H83: ASM(34) = &HF8
ASM(35) = &H2: ASM(36) = &H74: ASM(37) = &H61: ASM(38) = &H85: ASM(39) = &HC0
ASM(40) = &H74: ASM(41) = &H45: ASM(42) = &H48: ASM(43) = &H8B: ASM(44) = &HD
ASM(45) = &H5F: ASM(46) = &H0: ASM(47) = &H0: ASM(48) = &H0: ASM(49) = &H48
ASM(50) = &H85: ASM(51) = &HC9: ASM(52) = &H74: ASM(53) = &H51: ASM(54) = &H44
ASM(55) = &H8B: ASM(56) = &H44: ASM(57) = &H24: ASM(58) = &H30: ASM(59) = &H44
ASM(60) = &H89: ASM(61) = &HC0: ASM(62) = &H44: ASM(63) = &H2B: ASM(64) = &H5
ASM(65) = &H5B: ASM(66) = &H0: ASM(67) = &H0: ASM(68) = &H0: ASM(69) = &H89
ASM(70) = &H5: ASM(71) = &H55: ASM(72) = &H0: ASM(73) = &H0: ASM(74) = &H0
ASM(75) = &H4C: ASM(76) = &H1: ASM(77) = &H5: ASM(78) = &H56: ASM(79) = &H0
ASM(80) = &H0: ASM(81) = &H0: ASM(82) = &H4C: ASM(83) = &H8B: ASM(84) = &H5
ASM(85) = &H4F: ASM(86) = &H0: ASM(87) = &H0: ASM(88) = &H0: ASM(89) = &H4D
ASM(90) = &H69: ASM(91) = &HC0: ASM(92) = &H10: ASM(93) = &H27: ASM(94) = &H0
ASM(95) = &H0: ASM(96) = &H48: ASM(97) = &H8B: ASM(98) = &H15: ASM(99) = &H31
ASM(100) = &H0: ASM(101) = &H0: ASM(102) = &H0: ASM(103) = &H48: ASM(104) = &H8B
ASM(105) = &H1: ASM(106) = &HFF: ASM(107) = &H50: ASM(108) = &H38: ASM(109) = &HEB
ASM(110) = &H18: ASM(111) = &H48: ASM(112) = &H8B: ASM(113) = &H5: ASM(114) = &H42
ASM(115) = &H0: ASM(116) = &H0: ASM(117) = &H0: ASM(118) = &H48: ASM(119) = &H85
ASM(120) = &HC0: ASM(121) = &H74: ASM(122) = &HC: ASM(123) = &H48: ASM(124) = &H8B
ASM(125) = &H4C: ASM(126) = &H24: ASM(127) = &H20: ASM(128) = &H48: ASM(129) = &H8B
ASM(130) = &H54: ASM(131) = &H24: ASM(132) = &H28: ASM(133) = &HFF: ASM(134) = &HD0
ASM(135) = &H48: ASM(136) = &H83: ASM(137) = &HC4: ASM(138) = &H38: ASM(139) = &HC3
ASM(140) = &H90: ASM(141) = &H90: ASM(142) = &H90: ASM(143) = &H90: ASM(144) = &H0
ASM(145) = &H0: ASM(146) = &H0: ASM(147) = &H0: ASM(148) = &H0: ASM(149) = &H0
ASM(150) = &H0: ASM(151) = &H0: ASM(152) = &H0: ASM(153) = &H0: ASM(154) = &H0
ASM(155) = &H0: ASM(156) = &H0: ASM(157) = &H0: ASM(158) = &H0: ASM(159) = &H0
ASM(160) = &H0: ASM(161) = &H0: ASM(162) = &H0: ASM(163) = &H0: ASM(164) = &H90
ASM(165) = &H90: ASM(166) = &H90: ASM(167) = &H90: ASM(168) = &H0: ASM(169) = &H0
ASM(170) = &H0: ASM(171) = &H0: ASM(172) = &H0: ASM(173) = &H0: ASM(174) = &H0
ASM(175) = &H0: ASM(176) = &H0: ASM(177) = &H0: ASM(178) = &H0: ASM(179) = &H0
ASM(180) = &H0: ASM(181) = &H0: ASM(182) = &H0: ASM(183) = &H0: ASM(184) = &H0
ASM(185) = &H0: ASM(186) = &H0: ASM(187) = &H0: ASM(188) = &H0: ASM(189) = &H0
ASM(190) = &H0: ASM(191) = &H0
#Else
ASM(0) = &H53: ASM(1) = &HE8: ASM(2) = &H0: ASM(3) = &H0: ASM(4) = &H0
ASM(5) = &H0: ASM(6) = &H5B: ASM(7) = &H8B: ASM(8) = &H83: ASM(9) = &HA6
ASM(10) = &H0: ASM(11) = &H0: ASM(12) = &H0: ASM(13) = &H85: ASM(14) = &HC0
ASM(15) = &H74: ASM(16) = &HB: ASM(17) = &HFF: ASM(18) = &HD0: ASM(19) = &H83
ASM(20) = &HF8: ASM(21) = &H2: ASM(22) = &H74: ASM(23) = &H79: ASM(24) = &H85
ASM(25) = &HC0: ASM(26) = &H74: ASM(27) = &H5C: ASM(28) = &H8B: ASM(29) = &H8B
ASM(30) = &H92: ASM(31) = &H0: ASM(32) = &H0: ASM(33) = &H0: ASM(34) = &H85
ASM(35) = &HC9: ASM(36) = &H74: ASM(37) = &H6B: ASM(38) = &H8B: ASM(39) = &H44
ASM(40) = &H24: ASM(41) = &H14: ASM(42) = &H89: ASM(43) = &HC2: ASM(44) = &H2B
ASM(45) = &H83: ASM(46) = &H9A: ASM(47) = &H0: ASM(48) = &H0: ASM(49) = &H0
ASM(50) = &H89: ASM(51) = &H93: ASM(52) = &H9A: ASM(53) = &H0: ASM(54) = &H0
ASM(55) = &H0: ASM(56) = &H1: ASM(57) = &H83: ASM(58) = &H9E: ASM(59) = &H0
ASM(60) = &H0: ASM(61) = &H0: ASM(62) = &H83: ASM(63) = &H93: ASM(64) = &HA2
ASM(65) = &H0: ASM(66) = &H0: ASM(67) = &H0: ASM(68) = &H0: ASM(69) = &H8B
ASM(70) = &H83: ASM(71) = &H9E: ASM(72) = &H0: ASM(73) = &H0: ASM(74) = &H0
ASM(75) = &H8B: ASM(76) = &H93: ASM(77) = &HA2: ASM(78) = &H0: ASM(79) = &H0
ASM(80) = &H0: ASM(81) = &H52: ASM(82) = &HB9: ASM(83) = &H10: ASM(84) = &H27
ASM(85) = &H0: ASM(86) = &H0: ASM(87) = &HF7: ASM(88) = &HE1: ASM(89) = &H59
ASM(90) = &H69: ASM(91) = &HC9: ASM(92) = &H10: ASM(93) = &H27: ASM(94) = &H0
ASM(95) = &H0: ASM(96) = &H1: ASM(97) = &HCA: ASM(98) = &H52: ASM(99) = &H50
ASM(100) = &HFF: ASM(101) = &HB3: ASM(102) = &H96: ASM(103) = &H0: ASM(104) = &H0
ASM(105) = &H0: ASM(106) = &H8B: ASM(107) = &H8B: ASM(108) = &H92: ASM(109) = &H0
ASM(110) = &H0: ASM(111) = &H0: ASM(112) = &H51: ASM(113) = &H8B: ASM(114) = &H1
ASM(115) = &HFF: ASM(116) = &H50: ASM(117) = &H1C: ASM(118) = &HEB: ASM(119) = &H19
ASM(120) = &HFF: ASM(121) = &H74: ASM(122) = &H24: ASM(123) = &H10: ASM(124) = &HFF
ASM(125) = &H74: ASM(126) = &H24: ASM(127) = &HC: ASM(128) = &H8B: ASM(129) = &H83
ASM(130) = &HAA: ASM(131) = &H0: ASM(132) = &H0: ASM(133) = &H0: ASM(134) = &H85
ASM(135) = &HC0: ASM(136) = &H74: ASM(137) = &H4: ASM(138) = &HFF: ASM(139) = &HD0
ASM(140) = &HEB: ASM(141) = &H3: ASM(142) = &H83: ASM(143) = &HC4: ASM(144) = &H8
ASM(145) = &H5B: ASM(146) = &HC2: ASM(147) = &H10: ASM(148) = &H0: ASM(149) = &H90
ASM(150) = &H90: ASM(151) = &H90: ASM(152) = &H0: ASM(153) = &H0: ASM(154) = &H0
ASM(155) = &H0: ASM(156) = &H0: ASM(157) = &H0: ASM(158) = &H0: ASM(159) = &H0
ASM(160) = &H0: ASM(161) = &H0: ASM(162) = &H0: ASM(163) = &H0: ASM(164) = &H0
ASM(165) = &H0: ASM(166) = &H0: ASM(167) = &H0: ASM(168) = &H0: ASM(169) = &H0
ASM(170) = &H0: ASM(171) = &H0: ASM(172) = &H0: ASM(173) = &H0: ASM(174) = &H0
ASM(175) = &H0: ASM(176) = &H0: ASM(177) = &H0: ASM(178) = &H0: ASM(179) = &H0
#End If
ASMWrapper = VirtualAlloc(NULL_PTR, CODE_SIZE, MEM_COMMIT_RESERVE, PAGE_EXECUTE_READWRITE)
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
If PropID <> 0 Then KillTimer NULL_PTR, PropID
If ASMWrapper <> NULL_PTR Then VirtualFree ByVal ASMWrapper, 0, MEM_RELEASE
End Sub

Public Function Create(ByVal Owner As ITimer, Optional ByVal Key As String) As Boolean
Attribute Create.VB_Description = "Creates a new timer."
If PropID <> 0 Then Err.Raise 5, "CTimer", "Timer already created"
If Owner Is Nothing Then Err.Raise 380, "CTimer", "Required argument is missing"
ShadowObjectPointer = ObjPtr(Owner)
PropKey = Key
Call CreateTimer
Create = CBool(PropID <> 0)
End Function

Public Function Terminate() As Boolean
Attribute Terminate.VB_Description = "Terminates the current timer."
If PropID = 0 Then Err.Raise 5, "CTimer", "Timer must be created before it can be used"
Call DestroyTimer
ShadowObjectPointer = NULL_PTR
Terminate = CBool(PropID = 0)
End Function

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

Public Property Get Key() As String
Attribute Key.VB_Description = "Returns the key associated with the current or last terminated timer."
Key = PropKey
End Property

Public Property Get ElapsedTime() As Currency
Attribute ElapsedTime.VB_Description = "Returns the elapsed time in milliseconds, accumulated up to the last timer event and preserved after termination."
If ASMWrapper <> NULL_PTR Then
    Dim Int64 As Currency
    CopyMemory Int64, ByVal UnsignedAdd(ASMWrapper, PATCH_ELAPSEDTIME), 8
    If Int64 >= -92233720368.5477@ And Int64 <= 92233720368.5477@ Then
        ElapsedTime = Int64 * 10000@
    Else
        Err.Raise 6
    End If
End If
End Property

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

Private Sub CreateTimer()
If PropID <> 0 Or ASMWrapper = NULL_PTR Then Exit Sub
If ShadowObjectPointer <> NULL_PTR And PropInterval > 0 Then
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_OBJECTPOINTER), ShadowObjectPointer, PTR_SIZE
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_KEY), StrPtr(PropKey), PTR_SIZE
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_LASTTIME), GetTickCount(), 4
    CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_ELAPSEDTIME), 0@, 8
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
