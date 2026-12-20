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
Private Const CODE_SIZE As Long = 256
Private Const PATCH_OBJECTPOINTER As Long = 192
Private Const PATCH_KEY As Long = 200
Private Const PATCH_LASTTIME As Long = 208
Private Const PATCH_ELAPSEDTIME As Long = 216
Private Const PATCH_EBMODE As Long = 224
Private Const PATCH_KILLTIMER As Long = 232
Private Const PATCH_DEPTH As Long = 240
Private Const PATCH_FREEPENDING As Long = 244
Private Const PATCH_VIRTUALFREE As Long = 248
#Else
Private Const CODE_SIZE As Long = 256
Private Const PATCH_OBJECTPOINTER As Long = 216
Private Const PATCH_KEY As Long = 220
Private Const PATCH_LASTTIME As Long = 224
Private Const PATCH_ELAPSEDTIME As Long = 228
Private Const PATCH_EBMODE As Long = 236
Private Const PATCH_KILLTIMER As Long = 240
Private Const PATCH_DEPTH As Long = 244
Private Const PATCH_FREEPENDING As Long = 248
Private Const PATCH_VIRTUALFREE As Long = 252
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
ASM(15) = &H89: ASM(16) = &H4C: ASM(17) = &H24: ASM(18) = &H30: ASM(19) = &HFF
ASM(20) = &H5: ASM(21) = &HD7: ASM(22) = &H0: ASM(23) = &H0: ASM(24) = &H0
ASM(25) = &H48: ASM(26) = &H8B: ASM(27) = &H5: ASM(28) = &HC0: ASM(29) = &H0
ASM(30) = &H0: ASM(31) = &H0: ASM(32) = &H48: ASM(33) = &H85: ASM(34) = &HC0
ASM(35) = &H74: ASM(36) = &HB: ASM(37) = &HFF: ASM(38) = &HD0: ASM(39) = &H83
ASM(40) = &HF8: ASM(41) = &H2: ASM(42) = &H74: ASM(43) = &H61: ASM(44) = &H85
ASM(45) = &HC0: ASM(46) = &H74: ASM(47) = &H45: ASM(48) = &H48: ASM(49) = &H8B
ASM(50) = &HD: ASM(51) = &H89: ASM(52) = &H0: ASM(53) = &H0: ASM(54) = &H0
ASM(55) = &H48: ASM(56) = &H85: ASM(57) = &HC9: ASM(58) = &H74: ASM(59) = &H51
ASM(60) = &H44: ASM(61) = &H8B: ASM(62) = &H44: ASM(63) = &H24: ASM(64) = &H30
ASM(65) = &H44: ASM(66) = &H89: ASM(67) = &HC0: ASM(68) = &H44: ASM(69) = &H2B
ASM(70) = &H5: ASM(71) = &H85: ASM(72) = &H0: ASM(73) = &H0: ASM(74) = &H0
ASM(75) = &H89: ASM(76) = &H5: ASM(77) = &H7F: ASM(78) = &H0: ASM(79) = &H0
ASM(80) = &H0: ASM(81) = &H4C: ASM(82) = &H1: ASM(83) = &H5: ASM(84) = &H80
ASM(85) = &H0: ASM(86) = &H0: ASM(87) = &H0: ASM(88) = &H4C: ASM(89) = &H8B
ASM(90) = &H5: ASM(91) = &H79: ASM(92) = &H0: ASM(93) = &H0: ASM(94) = &H0
ASM(95) = &H4D: ASM(96) = &H69: ASM(97) = &HC0: ASM(98) = &H10: ASM(99) = &H27
ASM(100) = &H0: ASM(101) = &H0: ASM(102) = &H48: ASM(103) = &H8B: ASM(104) = &H15
ASM(105) = &H5B: ASM(106) = &H0: ASM(107) = &H0: ASM(108) = &H0: ASM(109) = &H48
ASM(110) = &H8B: ASM(111) = &H1: ASM(112) = &HFF: ASM(113) = &H50: ASM(114) = &H38
ASM(115) = &HEB: ASM(116) = &H18: ASM(117) = &H48: ASM(118) = &H8B: ASM(119) = &H5
ASM(120) = &H6C: ASM(121) = &H0: ASM(122) = &H0: ASM(123) = &H0: ASM(124) = &H48
ASM(125) = &H85: ASM(126) = &HC0: ASM(127) = &H74: ASM(128) = &HC: ASM(129) = &H48
ASM(130) = &H8B: ASM(131) = &H4C: ASM(132) = &H24: ASM(133) = &H20: ASM(134) = &H48
ASM(135) = &H8B: ASM(136) = &H54: ASM(137) = &H24: ASM(138) = &H28: ASM(139) = &HFF
ASM(140) = &HD0: ASM(141) = &HFF: ASM(142) = &HD: ASM(143) = &H5D: ASM(144) = &H0
ASM(145) = &H0: ASM(146) = &H0: ASM(147) = &H75: ASM(148) = &H25: ASM(149) = &H83
ASM(150) = &H3D: ASM(151) = &H58: ASM(152) = &H0: ASM(153) = &H0: ASM(154) = &H0
ASM(155) = &H0: ASM(156) = &H74: ASM(157) = &H1C: ASM(158) = &H48: ASM(159) = &H8D
ASM(160) = &HD: ASM(161) = &H5B: ASM(162) = &HFF: ASM(163) = &HFF: ASM(164) = &HFF
ASM(165) = &H31: ASM(166) = &HD2: ASM(167) = &H41: ASM(168) = &HB8: ASM(169) = &H0
ASM(170) = &H80: ASM(171) = &H0: ASM(172) = &H0: ASM(173) = &H48: ASM(174) = &H8B
ASM(175) = &H5: ASM(176) = &H44: ASM(177) = &H0: ASM(178) = &H0: ASM(179) = &H0
ASM(180) = &H48: ASM(181) = &H83: ASM(182) = &HC4: ASM(183) = &H38: ASM(184) = &HFF
ASM(185) = &HE0: ASM(186) = &H48: ASM(187) = &H83: ASM(188) = &HC4: ASM(189) = &H38
ASM(190) = &HC3: ASM(191) = &H90: ASM(192) = &H0: ASM(193) = &H0: ASM(194) = &H0
ASM(195) = &H0: ASM(196) = &H0: ASM(197) = &H0: ASM(198) = &H0: ASM(199) = &H0
ASM(200) = &H0: ASM(201) = &H0: ASM(202) = &H0: ASM(203) = &H0: ASM(204) = &H0
ASM(205) = &H0: ASM(206) = &H0: ASM(207) = &H0: ASM(208) = &H0: ASM(209) = &H0
ASM(210) = &H0: ASM(211) = &H0: ASM(212) = &H90: ASM(213) = &H90: ASM(214) = &H90
ASM(215) = &H90: ASM(216) = &H0: ASM(217) = &H0: ASM(218) = &H0: ASM(219) = &H0
ASM(220) = &H0: ASM(221) = &H0: ASM(222) = &H0: ASM(223) = &H0: ASM(224) = &H0
ASM(225) = &H0: ASM(226) = &H0: ASM(227) = &H0: ASM(228) = &H0: ASM(229) = &H0
ASM(230) = &H0: ASM(231) = &H0: ASM(232) = &H0: ASM(233) = &H0: ASM(234) = &H0
ASM(235) = &H0: ASM(236) = &H0: ASM(237) = &H0: ASM(238) = &H0: ASM(239) = &H0
ASM(240) = &H0: ASM(241) = &H0: ASM(242) = &H0: ASM(243) = &H0: ASM(244) = &H0
ASM(245) = &H0: ASM(246) = &H0: ASM(247) = &H0: ASM(248) = &H0: ASM(249) = &H0
ASM(250) = &H0: ASM(251) = &H0: ASM(252) = &H0: ASM(253) = &H0: ASM(254) = &H0
ASM(255) = &H0
#Else
ASM(0) = &H53: ASM(1) = &HE8: ASM(2) = &H0: ASM(3) = &H0: ASM(4) = &H0
ASM(5) = &H0: ASM(6) = &H5B: ASM(7) = &HFF: ASM(8) = &H83: ASM(9) = &HEE
ASM(10) = &H0: ASM(11) = &H0: ASM(12) = &H0: ASM(13) = &H8B: ASM(14) = &H83
ASM(15) = &HE6: ASM(16) = &H0: ASM(17) = &H0: ASM(18) = &H0: ASM(19) = &H85
ASM(20) = &HC0: ASM(21) = &H74: ASM(22) = &HB: ASM(23) = &HFF: ASM(24) = &HD0
ASM(25) = &H83: ASM(26) = &HF8: ASM(27) = &H2: ASM(28) = &H74: ASM(29) = &H79
ASM(30) = &H85: ASM(31) = &HC0: ASM(32) = &H74: ASM(33) = &H5C: ASM(34) = &H8B
ASM(35) = &H8B: ASM(36) = &HD2: ASM(37) = &H0: ASM(38) = &H0: ASM(39) = &H0
ASM(40) = &H85: ASM(41) = &HC9: ASM(42) = &H74: ASM(43) = &H6B: ASM(44) = &H8B
ASM(45) = &H44: ASM(46) = &H24: ASM(47) = &H14: ASM(48) = &H89: ASM(49) = &HC2
ASM(50) = &H2B: ASM(51) = &H83: ASM(52) = &HDA: ASM(53) = &H0: ASM(54) = &H0
ASM(55) = &H0: ASM(56) = &H89: ASM(57) = &H93: ASM(58) = &HDA: ASM(59) = &H0
ASM(60) = &H0: ASM(61) = &H0: ASM(62) = &H1: ASM(63) = &H83: ASM(64) = &HDE
ASM(65) = &H0: ASM(66) = &H0: ASM(67) = &H0: ASM(68) = &H83: ASM(69) = &H93
ASM(70) = &HE2: ASM(71) = &H0: ASM(72) = &H0: ASM(73) = &H0: ASM(74) = &H0
ASM(75) = &H8B: ASM(76) = &H83: ASM(77) = &HDE: ASM(78) = &H0: ASM(79) = &H0
ASM(80) = &H0: ASM(81) = &H8B: ASM(82) = &H93: ASM(83) = &HE2: ASM(84) = &H0
ASM(85) = &H0: ASM(86) = &H0: ASM(87) = &H52: ASM(88) = &HB9: ASM(89) = &H10
ASM(90) = &H27: ASM(91) = &H0: ASM(92) = &H0: ASM(93) = &HF7: ASM(94) = &HE1
ASM(95) = &H59: ASM(96) = &H69: ASM(97) = &HC9: ASM(98) = &H10: ASM(99) = &H27
ASM(100) = &H0: ASM(101) = &H0: ASM(102) = &H1: ASM(103) = &HCA: ASM(104) = &H52
ASM(105) = &H50: ASM(106) = &HFF: ASM(107) = &HB3: ASM(108) = &HD6: ASM(109) = &H0
ASM(110) = &H0: ASM(111) = &H0: ASM(112) = &H8B: ASM(113) = &H8B: ASM(114) = &HD2
ASM(115) = &H0: ASM(116) = &H0: ASM(117) = &H0: ASM(118) = &H51: ASM(119) = &H8B
ASM(120) = &H1: ASM(121) = &HFF: ASM(122) = &H50: ASM(123) = &H1C: ASM(124) = &HEB
ASM(125) = &H19: ASM(126) = &HFF: ASM(127) = &H74: ASM(128) = &H24: ASM(129) = &H10
ASM(130) = &HFF: ASM(131) = &H74: ASM(132) = &H24: ASM(133) = &HC: ASM(134) = &H8B
ASM(135) = &H83: ASM(136) = &HEA: ASM(137) = &H0: ASM(138) = &H0: ASM(139) = &H0
ASM(140) = &H85: ASM(141) = &HC0: ASM(142) = &H74: ASM(143) = &H4: ASM(144) = &HFF
ASM(145) = &HD0: ASM(146) = &HEB: ASM(147) = &H3: ASM(148) = &H83: ASM(149) = &HC4
ASM(150) = &H8: ASM(151) = &HFF: ASM(152) = &H8B: ASM(153) = &HEE: ASM(154) = &H0
ASM(155) = &H0: ASM(156) = &H0: ASM(157) = &H75: ASM(158) = &H33: ASM(159) = &H83
ASM(160) = &HBB: ASM(161) = &HF2: ASM(162) = &H0: ASM(163) = &H0: ASM(164) = &H0
ASM(165) = &H0: ASM(166) = &H74: ASM(167) = &H2A: ASM(168) = &H8B: ASM(169) = &H83
ASM(170) = &HF6: ASM(171) = &H0: ASM(172) = &H0: ASM(173) = &H0: ASM(174) = &H8D
ASM(175) = &H53: ASM(176) = &HFA: ASM(177) = &H5B: ASM(178) = &H8B: ASM(179) = &HC
ASM(180) = &H24: ASM(181) = &H89: ASM(182) = &H4C: ASM(183) = &H24: ASM(184) = &H4
ASM(185) = &H89: ASM(186) = &H54: ASM(187) = &H24: ASM(188) = &H8: ASM(189) = &HC7
ASM(190) = &H44: ASM(191) = &H24: ASM(192) = &HC: ASM(193) = &H0: ASM(194) = &H0
ASM(195) = &H0: ASM(196) = &H0: ASM(197) = &HC7: ASM(198) = &H44: ASM(199) = &H24
ASM(200) = &H10: ASM(201) = &H0: ASM(202) = &H80: ASM(203) = &H0: ASM(204) = &H0
ASM(205) = &H83: ASM(206) = &HC4: ASM(207) = &H4: ASM(208) = &HFF: ASM(209) = &HE0
ASM(210) = &H5B: ASM(211) = &HC2: ASM(212) = &H10: ASM(213) = &H0: ASM(214) = &H90
ASM(215) = &H90: ASM(216) = &H0: ASM(217) = &H0: ASM(218) = &H0: ASM(219) = &H0
ASM(220) = &H0: ASM(221) = &H0: ASM(222) = &H0: ASM(223) = &H0: ASM(224) = &H0
ASM(225) = &H0: ASM(226) = &H0: ASM(227) = &H0: ASM(228) = &H0: ASM(229) = &H0
ASM(230) = &H0: ASM(231) = &H0: ASM(232) = &H0: ASM(233) = &H0: ASM(234) = &H0
ASM(235) = &H0: ASM(236) = &H0: ASM(237) = &H0: ASM(238) = &H0: ASM(239) = &H0
ASM(240) = &H0: ASM(241) = &H0: ASM(242) = &H0: ASM(243) = &H0: ASM(244) = &H0
ASM(245) = &H0: ASM(246) = &H0: ASM(247) = &H0: ASM(248) = &H0: ASM(249) = &H0
ASM(250) = &H0: ASM(251) = &H0: ASM(252) = &H0: ASM(253) = &H0: ASM(254) = &H0
ASM(255) = &H0
#End If
ASMWrapper = VirtualAlloc(NULL_PTR, CODE_SIZE, MEM_COMMIT_RESERVE, PAGE_EXECUTE_READWRITE)
If ASMWrapper <> NULL_PTR Then
    CopyMemory ByVal ASMWrapper, ASM(0), CODE_SIZE
    Dim hMod As LongPtr
    If InIDE() = True Then
        Dim EbModeAddress As LongPtr, KillTimerAddress As LongPtr
        #If (VBA7 = 0) Then
        If GetModuleHandle(StrPtr("vb6.exe")) = &H400000 Then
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
    Dim VirtualFreeAddress As LongPtr
    hMod = GetModuleHandle(StrPtr("kernel32.dll"))
    If hMod <> NULL_PTR Then VirtualFreeAddress = GetProcAddress(hMod, "VirtualFree")
    If VirtualFreeAddress <> NULL_PTR Then CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_VIRTUALFREE), VirtualFreeAddress, PTR_SIZE
End If
End Sub

Private Sub Class_Terminate()
If PropID <> 0 Then KillTimer NULL_PTR, PropID
If ASMWrapper <> NULL_PTR Then
    Dim Depth As Long
    CopyMemory Depth, ByVal UnsignedAdd(ASMWrapper, PATCH_DEPTH), 4
    If Depth = 0 Then
        VirtualFree ByVal ASMWrapper, 0, MEM_RELEASE
    Else
        Dim VirtualFreeAddress As LongPtr
        CopyMemory VirtualFreeAddress, ByVal UnsignedAdd(ASMWrapper, PATCH_VIRTUALFREE), PTR_SIZE
        If VirtualFreeAddress <> NULL_PTR Then CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_FREEPENDING), 1&, 4
    End If
End If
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
