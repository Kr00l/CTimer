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
Private Const CODE_SIZE As Long = 280
Private Const PATCH_OBJECTPOINTER As Long = 216
Private Const PATCH_KEY As Long = 224
Private Const PATCH_LASTTIME As Long = 232
Private Const PATCH_ELAPSEDTIME As Long = 240
Private Const PATCH_EBMODE As Long = 248
Private Const PATCH_KILLTIMER As Long = 256
Private Const PATCH_DEPTH As Long = 264
Private Const PATCH_FREEPENDING As Long = 268
Private Const PATCH_VIRTUALFREE As Long = 272
#Else
Private Const CODE_SIZE As Long = 276
Private Const PATCH_OBJECTPOINTER As Long = 236
Private Const PATCH_KEY As Long = 240
Private Const PATCH_LASTTIME As Long = 244
Private Const PATCH_ELAPSEDTIME As Long = 248
Private Const PATCH_EBMODE As Long = 256
Private Const PATCH_KILLTIMER As Long = 260
Private Const PATCH_DEPTH As Long = 264
Private Const PATCH_FREEPENDING As Long = 268
Private Const PATCH_VIRTUALFREE As Long = 272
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
ASM(20) = &H5: ASM(21) = &HEF: ASM(22) = &H0: ASM(23) = &H0: ASM(24) = &H0
ASM(25) = &H48: ASM(26) = &H8B: ASM(27) = &H5: ASM(28) = &HD8: ASM(29) = &H0
ASM(30) = &H0: ASM(31) = &H0: ASM(32) = &H48: ASM(33) = &H85: ASM(34) = &HC0
ASM(35) = &H74: ASM(36) = &HB: ASM(37) = &HFF: ASM(38) = &HD0: ASM(39) = &H83
ASM(40) = &HF8: ASM(41) = &H2: ASM(42) = &H74: ASM(43) = &H6F: ASM(44) = &H85
ASM(45) = &HC0: ASM(46) = &H74: ASM(47) = &H45: ASM(48) = &H48: ASM(49) = &H8B
ASM(50) = &HD: ASM(51) = &HA1: ASM(52) = &H0: ASM(53) = &H0: ASM(54) = &H0
ASM(55) = &H48: ASM(56) = &H85: ASM(57) = &HC9: ASM(58) = &H74: ASM(59) = &H5F
ASM(60) = &H44: ASM(61) = &H8B: ASM(62) = &H44: ASM(63) = &H24: ASM(64) = &H30
ASM(65) = &H44: ASM(66) = &H89: ASM(67) = &HC0: ASM(68) = &H44: ASM(69) = &H2B
ASM(70) = &H5: ASM(71) = &H9D: ASM(72) = &H0: ASM(73) = &H0: ASM(74) = &H0
ASM(75) = &H89: ASM(76) = &H5: ASM(77) = &H97: ASM(78) = &H0: ASM(79) = &H0
ASM(80) = &H0: ASM(81) = &H4C: ASM(82) = &H1: ASM(83) = &H5: ASM(84) = &H98
ASM(85) = &H0: ASM(86) = &H0: ASM(87) = &H0: ASM(88) = &H4C: ASM(89) = &H8B
ASM(90) = &H5: ASM(91) = &H91: ASM(92) = &H0: ASM(93) = &H0: ASM(94) = &H0
ASM(95) = &H4D: ASM(96) = &H69: ASM(97) = &HC0: ASM(98) = &H10: ASM(99) = &H27
ASM(100) = &H0: ASM(101) = &H0: ASM(102) = &H48: ASM(103) = &H8B: ASM(104) = &H15
ASM(105) = &H73: ASM(106) = &H0: ASM(107) = &H0: ASM(108) = &H0: ASM(109) = &H48
ASM(110) = &H8B: ASM(111) = &H1: ASM(112) = &HFF: ASM(113) = &H50: ASM(114) = &H38
ASM(115) = &HEB: ASM(116) = &H26: ASM(117) = &H48: ASM(118) = &H8B: ASM(119) = &H5
ASM(120) = &H84: ASM(121) = &H0: ASM(122) = &H0: ASM(123) = &H0: ASM(124) = &H48
ASM(125) = &H85: ASM(126) = &HC0: ASM(127) = &H74: ASM(128) = &H1A: ASM(129) = &H48
ASM(130) = &H8B: ASM(131) = &H4C: ASM(132) = &H24: ASM(133) = &H20: ASM(134) = &H48
ASM(135) = &H8B: ASM(136) = &H54: ASM(137) = &H24: ASM(138) = &H28: ASM(139) = &HFF
ASM(140) = &HD0: ASM(141) = &H85: ASM(142) = &HC0: ASM(143) = &H74: ASM(144) = &HA
ASM(145) = &HC7: ASM(146) = &H5: ASM(147) = &H71: ASM(148) = &H0: ASM(149) = &H0
ASM(150) = &H0: ASM(151) = &H1: ASM(152) = &H0: ASM(153) = &H0: ASM(154) = &H0
ASM(155) = &HFF: ASM(156) = &HD: ASM(157) = &H67: ASM(158) = &H0: ASM(159) = &H0
ASM(160) = &H0: ASM(161) = &H75: ASM(162) = &H2A: ASM(163) = &H83: ASM(164) = &H3D
ASM(165) = &H62: ASM(166) = &H0: ASM(167) = &H0: ASM(168) = &H0: ASM(169) = &H0
ASM(170) = &H74: ASM(171) = &H21: ASM(172) = &H48: ASM(173) = &H8B: ASM(174) = &H5
ASM(175) = &H5D: ASM(176) = &H0: ASM(177) = &H0: ASM(178) = &H0: ASM(179) = &H48
ASM(180) = &H85: ASM(181) = &HC0: ASM(182) = &H74: ASM(183) = &H15: ASM(184) = &H48
ASM(185) = &H8D: ASM(186) = &HD: ASM(187) = &H41: ASM(188) = &HFF: ASM(189) = &HFF
ASM(190) = &HFF: ASM(191) = &H31: ASM(192) = &HD2: ASM(193) = &H41: ASM(194) = &HB8
ASM(195) = &H0: ASM(196) = &H80: ASM(197) = &H0: ASM(198) = &H0: ASM(199) = &H48
ASM(200) = &H83: ASM(201) = &HC4: ASM(202) = &H38: ASM(203) = &HFF: ASM(204) = &HE0
ASM(205) = &H48: ASM(206) = &H83: ASM(207) = &HC4: ASM(208) = &H38: ASM(209) = &HC3
ASM(210) = &H90: ASM(211) = &H90: ASM(212) = &H90: ASM(213) = &H90: ASM(214) = &H90
ASM(215) = &H90: ASM(216) = &H0: ASM(217) = &H0: ASM(218) = &H0: ASM(219) = &H0
ASM(220) = &H0: ASM(221) = &H0: ASM(222) = &H0: ASM(223) = &H0: ASM(224) = &H0
ASM(225) = &H0: ASM(226) = &H0: ASM(227) = &H0: ASM(228) = &H0: ASM(229) = &H0
ASM(230) = &H0: ASM(231) = &H0: ASM(232) = &H0: ASM(233) = &H0: ASM(234) = &H0
ASM(235) = &H0: ASM(236) = &H90: ASM(237) = &H90: ASM(238) = &H90: ASM(239) = &H90
ASM(240) = &H0: ASM(241) = &H0: ASM(242) = &H0: ASM(243) = &H0: ASM(244) = &H0
ASM(245) = &H0: ASM(246) = &H0: ASM(247) = &H0: ASM(248) = &H0: ASM(249) = &H0
ASM(250) = &H0: ASM(251) = &H0: ASM(252) = &H0: ASM(253) = &H0: ASM(254) = &H0
ASM(255) = &H0: ASM(256) = &H0: ASM(257) = &H0: ASM(258) = &H0: ASM(259) = &H0
ASM(260) = &H0: ASM(261) = &H0: ASM(262) = &H0: ASM(263) = &H0: ASM(264) = &H0
ASM(265) = &H0: ASM(266) = &H0: ASM(267) = &H0: ASM(268) = &H0: ASM(269) = &H0
ASM(270) = &H0: ASM(271) = &H0: ASM(272) = &H0: ASM(273) = &H0: ASM(274) = &H0
ASM(275) = &H0: ASM(276) = &H0: ASM(277) = &H0: ASM(278) = &H0: ASM(279) = &H0
#Else
ASM(0) = &H53: ASM(1) = &HE8: ASM(2) = &H0: ASM(3) = &H0: ASM(4) = &H0
ASM(5) = &H0: ASM(6) = &H5B: ASM(7) = &HFF: ASM(8) = &H83: ASM(9) = &H2
ASM(10) = &H1: ASM(11) = &H0: ASM(12) = &H0: ASM(13) = &H8B: ASM(14) = &H83
ASM(15) = &HFA: ASM(16) = &H0: ASM(17) = &H0: ASM(18) = &H0: ASM(19) = &H85
ASM(20) = &HC0: ASM(21) = &H74: ASM(22) = &HF: ASM(23) = &HFF: ASM(24) = &HD0
ASM(25) = &H83: ASM(26) = &HF8: ASM(27) = &H2: ASM(28) = &HF: ASM(29) = &H84
ASM(30) = &H87: ASM(31) = &H0: ASM(32) = &H0: ASM(33) = &H0: ASM(34) = &H85
ASM(35) = &HC0: ASM(36) = &H74: ASM(37) = &H5C: ASM(38) = &H8B: ASM(39) = &H8B
ASM(40) = &HE6: ASM(41) = &H0: ASM(42) = &H0: ASM(43) = &H0: ASM(44) = &H85
ASM(45) = &HC9: ASM(46) = &H74: ASM(47) = &H79: ASM(48) = &H8B: ASM(49) = &H44
ASM(50) = &H24: ASM(51) = &H14: ASM(52) = &H89: ASM(53) = &HC2: ASM(54) = &H2B
ASM(55) = &H83: ASM(56) = &HEE: ASM(57) = &H0: ASM(58) = &H0: ASM(59) = &H0
ASM(60) = &H89: ASM(61) = &H93: ASM(62) = &HEE: ASM(63) = &H0: ASM(64) = &H0
ASM(65) = &H0: ASM(66) = &H1: ASM(67) = &H83: ASM(68) = &HF2: ASM(69) = &H0
ASM(70) = &H0: ASM(71) = &H0: ASM(72) = &H83: ASM(73) = &H93: ASM(74) = &HF6
ASM(75) = &H0: ASM(76) = &H0: ASM(77) = &H0: ASM(78) = &H0: ASM(79) = &H8B
ASM(80) = &H83: ASM(81) = &HF2: ASM(82) = &H0: ASM(83) = &H0: ASM(84) = &H0
ASM(85) = &H8B: ASM(86) = &H93: ASM(87) = &HF6: ASM(88) = &H0: ASM(89) = &H0
ASM(90) = &H0: ASM(91) = &H52: ASM(92) = &HB9: ASM(93) = &H10: ASM(94) = &H27
ASM(95) = &H0: ASM(96) = &H0: ASM(97) = &HF7: ASM(98) = &HE1: ASM(99) = &H59
ASM(100) = &H69: ASM(101) = &HC9: ASM(102) = &H10: ASM(103) = &H27: ASM(104) = &H0
ASM(105) = &H0: ASM(106) = &H1: ASM(107) = &HCA: ASM(108) = &H52: ASM(109) = &H50
ASM(110) = &HFF: ASM(111) = &HB3: ASM(112) = &HEA: ASM(113) = &H0: ASM(114) = &H0
ASM(115) = &H0: ASM(116) = &H8B: ASM(117) = &H8B: ASM(118) = &HE6: ASM(119) = &H0
ASM(120) = &H0: ASM(121) = &H0: ASM(122) = &H51: ASM(123) = &H8B: ASM(124) = &H1
ASM(125) = &HFF: ASM(126) = &H50: ASM(127) = &H1C: ASM(128) = &HEB: ASM(129) = &H27
ASM(130) = &HFF: ASM(131) = &H74: ASM(132) = &H24: ASM(133) = &H10: ASM(134) = &HFF
ASM(135) = &H74: ASM(136) = &H24: ASM(137) = &HC: ASM(138) = &H8B: ASM(139) = &H83
ASM(140) = &HFE: ASM(141) = &H0: ASM(142) = &H0: ASM(143) = &H0: ASM(144) = &H85
ASM(145) = &HC0: ASM(146) = &H74: ASM(147) = &H12: ASM(148) = &HFF: ASM(149) = &HD0
ASM(150) = &H85: ASM(151) = &HC0: ASM(152) = &H74: ASM(153) = &HF: ASM(154) = &HC7
ASM(155) = &H83: ASM(156) = &H6: ASM(157) = &H1: ASM(158) = &H0: ASM(159) = &H0
ASM(160) = &H1: ASM(161) = &H0: ASM(162) = &H0: ASM(163) = &H0: ASM(164) = &HEB
ASM(165) = &H3: ASM(166) = &H83: ASM(167) = &HC4: ASM(168) = &H8: ASM(169) = &HFF
ASM(170) = &H8B: ASM(171) = &H2: ASM(172) = &H1: ASM(173) = &H0: ASM(174) = &H0
ASM(175) = &H75: ASM(176) = &H37: ASM(177) = &H83: ASM(178) = &HBB: ASM(179) = &H6
ASM(180) = &H1: ASM(181) = &H0: ASM(182) = &H0: ASM(183) = &H0: ASM(184) = &H74
ASM(185) = &H2E: ASM(186) = &H8B: ASM(187) = &H83: ASM(188) = &HA: ASM(189) = &H1
ASM(190) = &H0: ASM(191) = &H0: ASM(192) = &H85: ASM(193) = &HC0: ASM(194) = &H74
ASM(195) = &H24: ASM(196) = &H8D: ASM(197) = &H53: ASM(198) = &HFA: ASM(199) = &H5B
ASM(200) = &H8B: ASM(201) = &HC: ASM(202) = &H24: ASM(203) = &H89: ASM(204) = &H4C
ASM(205) = &H24: ASM(206) = &H4: ASM(207) = &H89: ASM(208) = &H54: ASM(209) = &H24
ASM(210) = &H8: ASM(211) = &HC7: ASM(212) = &H44: ASM(213) = &H24: ASM(214) = &HC
ASM(215) = &H0: ASM(216) = &H0: ASM(217) = &H0: ASM(218) = &H0: ASM(219) = &HC7
ASM(220) = &H44: ASM(221) = &H24: ASM(222) = &H10: ASM(223) = &H0: ASM(224) = &H80
ASM(225) = &H0: ASM(226) = &H0: ASM(227) = &H83: ASM(228) = &HC4: ASM(229) = &H4
ASM(230) = &HFF: ASM(231) = &HE0: ASM(232) = &H5B: ASM(233) = &HC2: ASM(234) = &H10
ASM(235) = &H0: ASM(236) = &H0: ASM(237) = &H0: ASM(238) = &H0: ASM(239) = &H0
ASM(240) = &H0: ASM(241) = &H0: ASM(242) = &H0: ASM(243) = &H0: ASM(244) = &H0
ASM(245) = &H0: ASM(246) = &H0: ASM(247) = &H0: ASM(248) = &H0: ASM(249) = &H0
ASM(250) = &H0: ASM(251) = &H0: ASM(252) = &H0: ASM(253) = &H0: ASM(254) = &H0
ASM(255) = &H0: ASM(256) = &H0: ASM(257) = &H0: ASM(258) = &H0: ASM(259) = &H0
ASM(260) = &H0: ASM(261) = &H0: ASM(262) = &H0: ASM(263) = &H0: ASM(264) = &H0
ASM(265) = &H0: ASM(266) = &H0: ASM(267) = &H0: ASM(268) = &H0: ASM(269) = &H0
ASM(270) = &H0: ASM(271) = &H0: ASM(272) = &H0: ASM(273) = &H0: ASM(274) = &H0
ASM(275) = &H0
#End If
ASMWrapper = VirtualAlloc(NULL_PTR, CODE_SIZE, MEM_COMMIT_RESERVE, PAGE_EXECUTE_READWRITE)
If ASMWrapper <> NULL_PTR Then
    CopyMemory ByVal ASMWrapper, ASM(0), CODE_SIZE
    Dim hMod As LongPtr
    If InIDE() = True Then
        Dim EbModeAddress As LongPtr, KillTimerAddress As LongPtr
        #If (VBA6 = 0) And (VBA7 = 0) Then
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
        CopyMemory ByVal UnsignedAdd(ASMWrapper, PATCH_FREEPENDING), 1&, 4
    End If
End If
End Sub

Public Function Create(ByVal Owner As ITimer, Optional ByVal Key As String) As Boolean
Attribute Create.VB_Description = "Creates a new timer."
If PropID <> 0 Then Err.Raise Number:=5, Description:="Timer already created"
If PropInterval <= 0 Then Err.Raise Number:=5, Description:="Interval must be greater than zero"
If Owner Is Nothing Then Err.Raise Number:=380, Description:="Required argument is missing"
ShadowObjectPointer = ObjPtr(Owner)
PropKey = Key
Call CreateTimer
Create = CBool(PropID <> 0)
End Function

Public Function Terminate() As Boolean
Attribute Terminate.VB_Description = "Terminates the current timer."
If PropID = 0 Then Err.Raise Number:=5, Description:="Timer must be created before it can be used"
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
