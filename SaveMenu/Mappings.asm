; Sprite mappings for the save menu, adapted from Sonic 3 & Knuckles.
; Each piece is 6 bytes: y offset, size, tile word, x offset.
; Tile numbers are relative to ArtTile_Save_Misc.

Map_SaveMenu:
	dc.w Map_SaveMenu_Blank-Map_SaveMenu	; $00
	dc.w Map_SaveMenu_Selector-Map_SaveMenu	; $01
	dc.w Map_SaveMenu_SelectorSmall-Map_SaveMenu	; $02
	dc.w Map_SaveMenu_Title-Map_SaveMenu	; $03
	dc.w Map_SaveMenu_SonicTails-Map_SaveMenu	; $04
	dc.w Map_SaveMenu_Sonic-Map_SaveMenu	; $05
	dc.w Map_SaveMenu_Tails-Map_SaveMenu	; $06
	dc.w Map_SaveMenu_Knuckles-Map_SaveMenu	; $07
	dc.w Map_SaveMenu_DeleteSign-Map_SaveMenu	; $08
	dc.w Map_SaveMenu_F09-Map_SaveMenu	; $09
	dc.w Map_SaveMenu_F0A-Map_SaveMenu	; $0A
	dc.w Map_SaveMenu_F0B-Map_SaveMenu	; $0B
	dc.w Map_SaveMenu_YesNo-Map_SaveMenu	; $0C
	dc.w Map_SaveMenu_Robotnik-Map_SaveMenu	; $0D
	dc.w Map_SaveMenu_Robotnik2-Map_SaveMenu	; $0E
	dc.w Map_SaveMenu_CharArrows-Map_SaveMenu	; $0F
	dc.w Map_SaveMenu_F10-Map_SaveMenu	; $10
	dc.w Map_SaveMenu_F11-Map_SaveMenu	; $11
	dc.w Map_SaveMenu_F12-Map_SaveMenu	; $12
	dc.w Map_SaveMenu_F13-Map_SaveMenu	; $13
	dc.w Map_SaveMenu_F14-Map_SaveMenu	; $14
	dc.w Map_SaveMenu_F15-Map_SaveMenu	; $15
	dc.w Map_SaveMenu_F16-Map_SaveMenu	; $16
	dc.w Map_SaveMenu_ZoneIcon-Map_SaveMenu	; $17
	dc.w Map_SaveMenu_Finish1-Map_SaveMenu	; $18
	dc.w Map_SaveMenu_Finish2-Map_SaveMenu	; $19
	dc.w Map_SaveMenu_LevelArrows-Map_SaveMenu	; $1A
	dc.w Map_SaveMenu_Finish3-Map_SaveMenu	; $1B
	dc.w Map_SaveMenu_F1C-Map_SaveMenu	; $1C
	dc.w Map_SaveMenu_F1D-Map_SaveMenu	; $1D
	dc.w Map_SaveMenu_F1E-Map_SaveMenu	; $1E
	dc.w Map_SaveMenu_F1F-Map_SaveMenu	; $1F
	dc.w Map_SaveMenu_F20-Map_SaveMenu	; $20
	dc.w Map_SaveMenu_F21-Map_SaveMenu	; $21
	dc.w Map_SaveMenu_F22-Map_SaveMenu	; $22
	dc.w Map_SaveMenu_Portrait-Map_SaveMenu	; $23
	dc.w Map_SaveMenu_KnucklesTails-Map_SaveMenu	; $24
Map_SaveMenu_Blank:	dc.w 0
Map_SaveMenu_Selector:	dc.w 18
	dc.b $A8, $00, $01, $07, $FF, $D8
	dc.b $A8, $0C, $01, $08, $FF, $E0
	dc.b $A8, $0C, $01, $08, $00, $00
	dc.b $A8, $00, $09, $07, $00, $20
	dc.b $B0, $03, $01, $0C, $FF, $D8
	dc.b $D0, $03, $01, $0C, $FF, $D8
	dc.b $F0, $03, $01, $0C, $FF, $D8
	dc.b $10, $03, $01, $0C, $FF, $D8
	dc.b $30, $03, $01, $0C, $FF, $D8
	dc.b $B0, $03, $09, $0C, $00, $20
	dc.b $D0, $03, $09, $0C, $00, $20
	dc.b $F0, $03, $09, $0C, $00, $20
	dc.b $10, $03, $09, $0C, $00, $20
	dc.b $30, $03, $09, $0C, $00, $20
	dc.b $50, $01, $01, $10, $FF, $D8
	dc.b $50, $0D, $01, $12, $FF, $E0
	dc.b $50, $0D, $01, $12, $00, $00
	dc.b $50, $01, $09, $10, $00, $20
Map_SaveMenu_SelectorSmall:	dc.w 14
	dc.b $A6, $00, $00, $F9, $FF, $D8
	dc.b $A6, $0C, $00, $FA, $FF, $E0
	dc.b $A6, $0C, $00, $FA, $00, $00
	dc.b $A6, $00, $08, $F9, $00, $20
	dc.b $AE, $03, $00, $FE, $FF, $D8
	dc.b $CE, $03, $00, $FE, $FF, $D8
	dc.b $EE, $00, $00, $FE, $FF, $D8
	dc.b $AE, $03, $00, $FE, $00, $20
	dc.b $CE, $03, $00, $FE, $00, $20
	dc.b $EE, $00, $00, $FE, $00, $20
	dc.b $F6, $00, $01, $02, $FF, $D8
	dc.b $F6, $0C, $01, $03, $FF, $E0
	dc.b $F6, $0C, $01, $03, $00, $00
	dc.b $F6, $00, $09, $02, $00, $20
Map_SaveMenu_Title:	dc.w 4
	dc.b $F4, $0E, $20, $42, $FF, $C8
	dc.b $F4, $0E, $20, $4E, $FF, $E8
	dc.b $F4, $0E, $20, $5A, $00, $08
	dc.b $F4, $06, $20, $66, $00, $28
Map_SaveMenu_SonicTails:	dc.w 6
	dc.b $D8, $0E, $28, $6C, $FF, $E8
	dc.b $F0, $09, $28, $78, $FF, $F0
	dc.b $D6, $00, $28, $7E, $00, $00
	dc.b $DE, $0D, $28, $7F, $FF, $F8
	dc.b $EE, $0D, $28, $87, $00, $00
	dc.b $F6, $00, $28, $8F, $FF, $F8
Map_SaveMenu_Sonic:	dc.w 2
	dc.b $D8, $0E, $28, $6C, $FF, $EE
	dc.b $F0, $09, $28, $78, $FF, $F6
Map_SaveMenu_Tails:	dc.w 4
	dc.b $D8, $00, $20, $7E, $FF, $FF
	dc.b $E0, $0D, $20, $7F, $FF, $EF
	dc.b $F0, $0D, $20, $87, $FF, $E7
	dc.b $F8, $00, $20, $8F, $00, $07
Map_SaveMenu_Knuckles:	dc.w 3
	dc.b $D8, $0E, $28, $90, $FF, $F3
	dc.b $F0, $08, $28, $9C, $FF, $F3
	dc.b $F8, $0C, $28, $9F, $FF, $F3
Map_SaveMenu_DeleteSign:	dc.w 2
	dc.b $B8, $0E, $20, $A3, $FF, $E4
	dc.b $B8, $02, $20, $AF, $00, $04
Map_SaveMenu_F09:	dc.w 1
	dc.b $B8, $0A, $20, $B2, $FF, $EC
Map_SaveMenu_F0A:	dc.w 1
	dc.b $B8, $02, $20, $BB, $FF, $F4
Map_SaveMenu_F0B:	dc.w 1
	dc.b $B8, $0A, $20, $B2, $FF, $EC
Map_SaveMenu_YesNo:	dc.w 2
	dc.b $B8, $0E, $20, $BE, $FF, $E4
	dc.b $B8, $02, $20, $CA, $00, $04
Map_SaveMenu_Robotnik:	dc.w 3
	dc.b $D0, $0F, $20, $CD, $FF, $EC
	dc.b $D8, $02, $20, $DD, $00, $0C
	dc.b $F0, $09, $20, $E0, $FF, $F4
Map_SaveMenu_Robotnik2:	dc.w 3
	dc.b $D0, $0F, $20, $E6, $FF, $EC
	dc.b $D8, $02, $20, $F6, $00, $0C
	dc.b $F0, $09, $20, $E0, $FF, $F4
Map_SaveMenu_CharArrows:	dc.w 2
	dc.b $C6, $05, $01, $1E, $FF, $F8
	dc.b $02, $05, $11, $1E, $FF, $F8
Map_SaveMenu_F10:	dc.w 1
	dc.b $CE, $00, $C1, $22, $FF, $FC
Map_SaveMenu_F11:	dc.w 1
	dc.b $D8, $00, $41, $23, $FF, $E8
Map_SaveMenu_F12:	dc.w 1
	dc.b $D8, $00, $41, $24, $00, $10
Map_SaveMenu_F13:	dc.w 1
	dc.b $EE, $00, $41, $25, $FF, $E3
Map_SaveMenu_F14:	dc.w 1
	dc.b $EE, $00, $41, $26, $00, $15
Map_SaveMenu_F15:	dc.w 1
	dc.b $FF, $00, $41, $27, $FF, $F1
Map_SaveMenu_F16:	dc.w 1
	dc.b $FF, $00, $41, $28, $00, $07
Map_SaveMenu_ZoneIcon:	dc.w 6
	dc.b $88, $0F, $63, $1B, $FF, $D8
	dc.b $88, $0F, $63, $2B, $FF, $F8
	dc.b $88, $07, $63, $3B, $00, $18
	dc.b $A8, $0E, $63, $43, $FF, $D8
	dc.b $A8, $0E, $63, $4F, $FF, $F8
	dc.b $A8, $06, $63, $5B, $00, $18
Map_SaveMenu_Finish1:	dc.w 6
	dc.b $88, $0F, $61, $29, $FF, $D8
	dc.b $88, $0F, $61, $39, $FF, $F8
	dc.b $88, $07, $61, $49, $00, $18
	dc.b $A8, $0E, $61, $51, $FF, $D8
	dc.b $A8, $0E, $61, $5D, $FF, $F8
	dc.b $A8, $06, $61, $69, $00, $18
Map_SaveMenu_Finish2:	dc.w 6
	dc.b $88, $0F, $61, $6F, $FF, $D8
	dc.b $88, $0F, $61, $7F, $FF, $F8
	dc.b $88, $07, $61, $8F, $00, $18
	dc.b $A8, $0E, $61, $97, $FF, $D8
	dc.b $A8, $0E, $61, $A3, $FF, $F8
	dc.b $A8, $06, $61, $AF, $00, $18
Map_SaveMenu_LevelArrows:	dc.w 2
	dc.b $88, $05, $01, $1E, $FF, $F8
	dc.b $C0, $05, $11, $1E, $FF, $F8
Map_SaveMenu_Finish3:	dc.w 6
	dc.b $88, $0F, $61, $B5, $FF, $D8
	dc.b $88, $0F, $61, $C5, $FF, $F8
	dc.b $88, $07, $61, $D5, $00, $18
	dc.b $A8, $0E, $61, $DD, $FF, $D8
	dc.b $A8, $0E, $61, $E9, $FF, $F8
	dc.b $A8, $06, $61, $F5, $00, $18
Map_SaveMenu_F1C:	dc.w 1
	dc.b $CE, $05, $C2, $2F, $FF, $F8
Map_SaveMenu_F1D:	dc.w 1
	dc.b $D8, $05, $42, $33, $FF, $E4
Map_SaveMenu_F1E:	dc.w 1
	dc.b $D8, $05, $42, $37, $00, $0C
Map_SaveMenu_F1F:	dc.w 1
	dc.b $EE, $05, $42, $3B, $FF, $DF
Map_SaveMenu_F20:	dc.w 1
	dc.b $EE, $05, $42, $3F, $00, $11
Map_SaveMenu_F21:	dc.w 1
	dc.b $FF, $05, $C2, $43, $FF, $ED
Map_SaveMenu_F22:	dc.w 1
	dc.b $FF, $05, $C2, $47, $00, $03
Map_SaveMenu_Portrait:	dc.w 6
	dc.b $88, $0F, $63, $1B, $FF, $D8
	dc.b $A8, $0E, $63, $2B, $FF, $D8
	dc.b $88, $0F, $63, $37, $FF, $F8
	dc.b $A8, $0E, $63, $47, $FF, $F8
	dc.b $88, $07, $63, $53, $00, $18
	dc.b $A8, $06, $63, $5B, $00, $18
; Knuckles & Tails: Knuckles (frame 7) in front of the Tails pieces from Sonic & Tails (frame 4).
Map_SaveMenu_KnucklesTails:	dc.w 7
	dc.b $D8, $0E, $20, $90, $FF, $E5
	dc.b $F0, $08, $20, $9C, $FF, $ED
	dc.b $F8, $0C, $20, $9F, $FF, $E5
	dc.b $D6, $00, $28, $7E, $00, $00
	dc.b $DE, $0D, $28, $7F, $FF, $F8
	dc.b $EE, $0D, $28, $87, $00, $00
	dc.b $F6, $00, $28, $8F, $FF, $F8
