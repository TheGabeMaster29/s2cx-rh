; ===========================================================================
; Save menu and campaign saves
;
; The save menu is laid out like Sonic 3 & Knuckles' data select screen:
; No Save, eight files and Delete. The character picked here is stored in
; the save slot and in Campaign_Character. It never reads or writes
; Player_option.
; ===========================================================================

; ---------------------------------------------------------------------------
; SRAM
; ---------------------------------------------------------------------------

; Load the campaign save block, falling back to the backup copy.
LoadSaveData:
	clr.l	(Save_pointer).w
	clr.b	(Campaign_Character_Active).w
	clr.b	(Campaign_Character).w
	move.b	#1,(SaveMenu_Entry).w
	clr.b	(SaveMenu_NoSaveChar).w

	lea	(SRAM_SaveData).l,a0
	bsr.s	SaveData_Read
	beq.s	.done
	lea	(SRAM_SaveData_Backup).l,a0
	bsr.s	SaveData_Read
	beq.s	.restore

	lea	(Saved_data).w,a1
	moveq	#save_slot_count-1,d1
.clear:
	bsr.w	SaveSlot_Clear
	lea	save_size(a1),a1
	dbf	d1,.clear
	move.w	#save_marker,(a1)
.restore:
	bsr.w	SaveData_Write
.done:
	rts

; a0 = SRAM address. Returns Z set if the block is valid.
SaveData_Read:
	move.b	#1,(SRAM_Write).l
	lea	(Saved_data).w,a1
	moveq	#bytesToWcnt(save_block_size),d0
.loop:
	movep.w	0(a0),d1
	move.w	d1,(a1)+
	addq.w	#4,a0
	dbf	d0,.loop
	move.b	#0,(SRAM_Write).l
	cmpi.w	#save_marker,(Saved_data+save_marker_offset).w
	bne.s	.done
	bsr.s	SaveData_Checksum
	cmp.w	(Saved_data+save_marker_offset+2).w,d0
.done:
	rts

SaveData_Checksum:
	lea	(Saved_data).w,a1
	moveq	#bytesToWcnt(save_marker_offset+2),d1
	moveq	#0,d0
.loop:
	move.w	(a1)+,d2
	eor.w	d2,d0
	lsr.w	#1,d0
	bcc.s	.next
	eori.w	#$8810,d0
.next:
	dbf	d1,.loop
	rts

; Write Saved_data to the primary and backup SRAM blocks.
SaveData_Write:
	move.w	#save_marker,(Saved_data+save_marker_offset).w
	bsr.s	SaveData_Checksum
	move.w	d0,(Saved_data+save_marker_offset+2).w
	move.w	sr,-(sp)
	move	#$2700,sr
	move.b	#1,(SRAM_Write).l
	lea	(SRAM_SaveData).l,a0
	lea	(SRAM_SaveData_Backup).l,a2
	lea	(Saved_data).w,a1
	moveq	#bytesToWcnt(save_block_size),d0
.loop:
	move.w	(a1)+,d1
	movep.w	d1,0(a0)
	movep.w	d1,0(a2)
	addq.w	#4,a0
	addq.w	#4,a2
	dbf	d0,.loop
	move.b	#0,(SRAM_Write).l
	move.w	(sp)+,sr
	rts

; a1 = slot
SaveSlot_Clear:
	clr.l	(a1)
	clr.l	4(a1)
	move.b	#$80,save_status(a1)
	move.w	#$0300,save_lives(a1)
	rts

; Forget the active save slot and the save menu's character choice.
EndSaveSession:
	clr.l	(Save_pointer).w
	clr.b	(Campaign_Character_Active).w
	rts

; ---------------------------------------------------------------------------
; Campaign save hooks. All registers are preserved.
; ---------------------------------------------------------------------------

SaveGame:
	movem.l	d0-d3/a0-a2,-(sp)
	move.w	(Current_ZoneAndAct).w,d3
	bra.s	SaveGame_Common

; Act transitions keep the destination act in Apparent_ZoneAndAct until the
; player walks into it.
SaveGame_Transition:
	movem.l	d0-d3/a0-a2,-(sp)
	move.w	(Apparent_ZoneAndAct).w,d3

SaveGame_Common:
	bsr.s	SaveGame_GetSlot
	beq.s	SaveGame_Done
	tst.b	save_status(a1)
	bne.s	.keepLevel		; completed files stay completed while replaying
	move.w	d3,save_current_zone(a1)
.keepLevel:
	bsr.s	SaveGame_StoreStats
	bsr.w	SaveData_Write
SaveGame_Done:
	movem.l	(sp)+,d0-d3/a0-a2
	rts

SaveGame_GameOver:
	movem.l	d0-d3/a0-a2,-(sp)
	bsr.s	SaveGame_GetSlot
	beq.s	SaveGame_Done
	bsr.s	SaveGame_StoreStats
	move.b	#3,save_lives(a1)
	bsr.w	SaveData_Write
	bra.s	SaveGame_Done

SaveGame_Complete:
	movem.l	d0-d3/a0-a2,-(sp)
	bsr.s	SaveGame_GetSlot
	beq.s	SaveGame_Done
	move.w	#death_egg_zone_act_1,save_current_zone(a1)
	moveq	#1,d0
	cmpi.b	#7,(Emerald_count).w
	blo.s	.setStatus
	moveq	#2,d0
.setStatus:
	move.b	d0,save_status(a1)
	bsr.s	SaveGame_StoreStats
	bsr.w	SaveData_Write
	bra.s	SaveGame_Done

SaveGame_GetSlot:
	tst.w	(Two_player_mode).w
	bne.s	.none
	tst.w	(Demo_mode_flag).w
	bne.s	.none
	move.l	(Save_pointer).w,d0
	movea.l	d0,a1
	tst.l	d0
	rts
.none:
	moveq	#0,d0
	rts

SaveGame_StoreStats:
	move.b	(Life_count).w,d0
	bne.s	.lives
	moveq	#3,d0
.lives:
	cmpi.b	#99,d0
	bls.s	.storeLives
	moveq	#99,d0
.storeLives:
	move.b	d0,save_lives(a1)
	move.b	(Continue_count).w,d0
	cmpi.b	#99,d0
	bls.s	.storeContinues
	moveq	#99,d0
.storeContinues:
	move.b	d0,save_continues(a1)
	move.b	(Current_Special_Stage).w,save_special_stage(a1)

	lea	(Got_Emeralds_array).w,a0
	moveq	#0,d0
	moveq	#0,d1
	moveq	#0,d2
.emerald:
	tst.b	(a0)+
	beq.s	.nextEmerald
	bset	d1,d0
	addq.b	#1,d2
.nextEmerald:
	addq.b	#1,d1
	cmpi.b	#7,d1
	blo.s	.emerald
	; Emerald_count can be ahead of the array after a cheat.
.fill:
	cmp.b	(Emerald_count).w,d2
	bhs.s	.storeEmeralds
	cmpi.b	#7,d2
	bhs.s	.storeEmeralds
	bset	d2,d0
	addq.b	#1,d2
	bra.s	.fill
.storeEmeralds:
	move.b	d0,save_emeralds(a1)
	rts

; ---------------------------------------------------------------------------
; Save menu screen
; ---------------------------------------------------------------------------

SaveMenu_Layout = Chunk_Table		; 128x32 card layout
SaveMenu_Plane = Chunk_Table+$2000	; 64x32 window of that layout for plane A
SaveMenu_Scratch = Chunk_Table+$3000

	phase	Object_RAM
SaveMenu_RAM:
SaveMenu_Frame:		ds.w 1
SaveMenu_WorldX:	ds.w 1		; selector position in layout space
SaveMenu_CameraX:	ds.w 1
SaveMenu_CursorX:	ds.w 1
SaveMenu_DeleteX:	ds.w 1
SaveMenu_Icon:		ds.w 1		; icon currently in VRAM
SaveMenu_Moving:	ds.b 1
SaveMenu_MoveDir:	ds.b 1
SaveMenu_Delete:	ds.b 1		; 0 idle, 1 choosing, 2 confirming, 3 returning
SaveMenu_DeleteAnim:	ds.b 1
SaveMenu_Dirty:		ds.b 1
SaveMenu_Replay:	ds.b 1
SaveMenu_Flicker:	ds.b 1
SaveMenu_Input:		ds.b 1
SaveMenu_PlaneCol:	ds.w 1
SaveMenu_Upload:	ds.b 1
			ds.b 1
SaveMenu_Chars:		ds.b save_slot_count
SaveMenu_RAM_End:
	dephase

SaveMenu_LevelCount = 20
; asw treats a forward equate used as a displacement as the current address.
; That address does not fit in a 68000 displacement, so this has to be defined
; before lea SaveMenu_LevelSize(a0),a0. asl accepts the forward reference.
SaveMenu_LevelSize = 10
SaveMenu_Confirm = button_A_mask|button_C_mask|button_start_mask

SaveMenu:
	jsr	(ClearPLC).l
	jsr	(Pal_FadeToBlack).l
	move	#$2700,sr
	move.w	(VDP_Reg1_val).w,d0
	andi.b	#$BF,d0
	move.w	d0,(VDP_control_port).l
	jsr	(ClearScreen).l
	lea	(VDP_control_port).l,a6
	move.w	#$8004,(a6)
	move.w	#$8200|(VRAM_Plane_A_Name_Table/$400),(a6)
	move.w	#$8400|(VRAM_Plane_B_Name_Table/$2000),(a6)
	move.w	#$8500|(VRAM_Sprite_Attribute_Table/$200),(a6)
	move.w	#$8700,(a6)
	move.w	#$8B00,(a6)		; full-screen scrolling
	move.w	#$8C81,(a6)
	move.w	#$8D00|(VRAM_Horiz_Scroll_Table/$400),(a6)
	move.w	#$9001,(a6)
	move.w	#$9200,(a6)
	clr.b	(Water_fullscreen_flag).w
	ResetDMAQueue

	clearRAM Sprite_Table_Input,Sprite_Table_Input_End
	clearRAM Object_RAM,Object_RAM_End
	clearRAM Camera_RAM,Camera_RAM_End
	clearRAM Normal_palette,Target_palette_End

	; Art
	lea	(ArtKos_SaveMenuBG).l,a0
	move.l	#vdpComm(tiles_to_bytes(ArtTile_Save_BG),VRAM,WRITE),d7
	bsr.w	SaveMenu_LoadKos
	lea	(ArtKos_SaveMenuMisc).l,a0
	move.l	#vdpComm(tiles_to_bytes(ArtTile_Save_Misc),VRAM,WRITE),d7
	bsr.w	SaveMenu_LoadKos
	lea	(ArtKos_SaveMenuExtra).l,a0
	move.l	#vdpComm(tiles_to_bytes(ArtTile_Save_Extra),VRAM,WRITE),d7
	bsr.w	SaveMenu_LoadKos
	move.l	#vdpComm(tiles_to_bytes(ArtTile_Save_Text),VRAM,WRITE),(VDP_control_port).l
	lea	(ArtNem_FontStuff).l,a0
	jsr	(NemDec).l

	; Background
	lea	(MapEni_SaveMenuBG).l,a0
	lea	(Chunk_Table).l,a1
	move.w	#make_art_tile(ArtTile_Save_BG,0,0),d0
	jsr	(EniDec).l
	lea	(Chunk_Table).l,a1
	move.l	#vdpComm(VRAM_Plane_B_Name_Table,VRAM,WRITE),d0
	moveq	#40-1,d1
	moveq	#28-1,d2
	jsr	(PlaneMapToVRAM_H40).l

	; Card layout
	clearRAM SaveMenu_Layout,SaveMenu_Scratch
	lea	(MapEni_SaveMenuLayout).l,a0
	lea	(SaveMenu_Scratch).l,a1
	move.w	#make_art_tile(ArtTile_Save_Misc,0,1),d0
	jsr	(EniDec).l

	lea	(SaveMenu_Scratch+$222).l,a0
	lea	(SaveMenu_Layout+$102).l,a1
	moveq	#11-1,d0
	moveq	#12-1,d1
	bsr.w	SaveMenu_CopyMap
	lea	(SaveMenu_Scratch+$222).l,a0
	lea	(SaveMenu_Layout+$1E8).l,a1
	moveq	#11-1,d0
	moveq	#12-1,d1
	bsr.w	SaveMenu_CopyMap

	lea	(SaveMenu_Layout+$118).l,a3
	moveq	#save_slot_count-1,d6
.cards:
	lea	(SaveMenu_Scratch).l,a0
	movea.l	a3,a1
	moveq	#13-1,d0
	moveq	#21-1,d1
	bsr.w	SaveMenu_CopyMap
	lea	(SaveMenu_Scratch+$104).l,a0
	lea	$D00(a3),a1
	moveq	#13-1,d0
	moveq	#11-1,d1
	bsr.w	SaveMenu_CopyMap
	lea	$1A(a3),a3
	dbf	d6,.cards

	lea	(SaveMenu_TextNo).l,a0
	lea	(SaveMenu_Layout+$C06).l,a1
	bsr.w	SaveMenu_Text
	lea	(SaveMenu_TextSave).l,a0
	lea	(SaveMenu_Layout+$C0C).l,a1
	bsr.w	SaveMenu_Text
	lea	(SaveMenu_TextDelete).l,a0
	lea	(SaveMenu_Layout+$CEC).l,a1
	bsr.w	SaveMenu_Text

	; Palettes
	lea	(Pal_SaveMenuBG).l,a0
	lea	(Target_palette).w,a1
	moveq	#bytesToLcnt($60),d0
.palette:
	move.l	(a0)+,(a1)+
	dbf	d0,.palette

	; Slot state
	lea	(Saved_data).w,a1
	lea	(SaveMenu_Chars).w,a2
	moveq	#save_slot_count-1,d1
.slots:
	move.b	save_player_mode(a1),d0
	cmpi.b	#4,d0
	bls.s	.charOK
	moveq	#0,d0
	move.b	d0,save_player_mode(a1)
.charOK:
	move.b	d0,(a2)+
	lea	save_size(a1),a1
	dbf	d1,.slots

	cmpi.b	#9,(SaveMenu_Entry).w
	bls.s	.entryOK
	move.b	#1,(SaveMenu_Entry).w
.entryOK:
	moveq	#0,d0
	move.b	(SaveMenu_Entry).w,d0
	mulu.w	#$68,d0
	addi.w	#$A8,d0
	move.w	d0,(SaveMenu_WorldX).w
	move.w	#$448,(SaveMenu_DeleteX).w
	move.w	#-1,(SaveMenu_Icon).w
	move.b	#SaveMenu_LevelCount,(SaveMenu_Replay).w
	bsr.w	SaveMenu_UpdateCamera
	bsr.w	SaveMenu_UpdateSlots
	bsr.w	SaveMenu_FillPlane
	bsr.w	SaveMenu_UpdateIcon
	bsr.w	SaveMenu_BuildSprites
	; Fade in with the selected card's palette.
	lea	(Normal_palette_line4).w,a0
	lea	(Target_palette_line4).w,a1
	moveq	#bytesToLcnt($20),d0
.cardPal:
	move.l	(a0),(a1)+
	clr.l	(a0)+
	dbf	d0,.cardPal

	music	mus_Options
	move.b	#VintID_SaveMenu,(Vint_routine).w
	jsr	(WaitForVint).l
	move.w	(VDP_Reg1_val).w,d0
	ori.b	#$40,d0
	move.w	d0,(VDP_control_port).l
	jsr	(Pal_FadeFromBlack).l

SaveMenu_Loop:
	move.b	#VintID_SaveMenu,(Vint_routine).w
	jsr	(WaitForVint).l
	addq.w	#1,(SaveMenu_Frame).w
	move.b	(Ctrl_1_Press).w,(SaveMenu_Input).w
	bsr.w	SaveMenu_Controls
	cmpi.b	#GameModeID_SaveMenu,(Game_Mode).w
	bne.s	SaveMenu_Exit
	bsr.w	SaveMenu_UpdateDelete
	bsr.w	SaveMenu_UpdateCamera
	tst.b	(SaveMenu_Dirty).w
	beq.s	.noSlots
	clr.b	(SaveMenu_Dirty).w
	bsr.w	SaveMenu_UpdateSlots
	bsr.w	SaveMenu_FillPlane
.noSlots:
	bsr.w	SaveMenu_ScrollPlane
	move.w	(SaveMenu_Frame).w,d0
	andi.w	#3,d0
	bne.s	.noStatic
	bsr.w	SaveMenu_AnimateStatic
.noStatic:
	bsr.w	SaveMenu_UpdateIcon
	bsr.w	SaveMenu_BuildSprites
	bsr.w	SaveMenu_FlickerEmeralds
	bra.s	SaveMenu_Loop

SaveMenu_Exit:
	cmpi.b	#GameModeID_Level,(Game_Mode).w
	bne.s	.back
	sfx	sfx_EnterSS
	command	Mus_FadeOut
	jsr	(Pal_FadeToBlack).l
	move	#$2700,sr
	ResetDMAQueue
	move.w	#$8B03,(VDP_control_port).l
	moveq	#PLCID_Std1,d0
	jsr	(RunPLC_ROM).l
	move	#$2300,sr
	rts
.back:
	command	Mus_FadeOut
	rts

; a0 = Kosinski art, d7 = VDP write command
SaveMenu_LoadKos:
	move.l	d7,-(sp)
	lea	(Chunk_Table).l,a1
	jsr	(KosDec).l
	move.l	a1,d0
	lea	(Chunk_Table).l,a0
	sub.l	a0,d0
	lsr.l	#2,d0
	subq.w	#1,d0
	lea	(VDP_data_port).l,a6
	move.l	(sp)+,4(a6)
.loop:
	move.l	(a0)+,(a6)
	dbf	d0,.loop
	rts

; a0 = source map, a1 = destination in SaveMenu_Layout, d0 = width-1, d1 = height-1
SaveMenu_CopyMap:
	movea.l	a1,a2
	move.w	d0,d2
.row:
	move.w	(a0)+,(a2)+
	dbf	d2,.row
	lea	$100(a1),a1
	dbf	d1,SaveMenu_CopyMap
	rts

; a0 = text, a1 = destination
SaveMenu_Text:
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.done
	beq.s	.space
	addi.w	#make_art_tile(ArtTile_Save_Text-$10,1,1),d0
	move.w	d0,(a1)+
	bra.s	SaveMenu_Text
.space:
	move.w	#$8000,(a1)+
	bra.s	SaveMenu_Text
.done:
	rts

; ---------------------------------------------------------------------------
; Controls
; ---------------------------------------------------------------------------

SaveMenu_Controls:
	tst.b	(SaveMenu_Moving).w
	beq.s	.idle
	move.b	(SaveMenu_MoveDir).w,d0
	ext.w	d0
	add.w	d0,(SaveMenu_WorldX).w
	subq.b	#1,(SaveMenu_Moving).w
	rts

.idle:
	move.b	(SaveMenu_Input).w,d4
	cmpi.b	#2,(SaveMenu_Delete).w
	beq.w	SaveMenu_ConfirmDelete
	cmpi.b	#3,(SaveMenu_Delete).w
	beq.w	SaveMenu_Return

	btst	#button_left,d4
	beq.s	.right
	moveq	#0,d0
	tst.b	(SaveMenu_Delete).w
	beq.s	.leftLimit
	moveq	#1,d0
.leftLimit:
	cmp.b	(SaveMenu_Entry).w,d0
	bhs.s	.right
	subq.b	#1,(SaveMenu_Entry).w
	moveq	#-8,d0
	bra.s	.move

.right:
	btst	#button_right,d4
	beq.s	.action
	cmpi.b	#9,(SaveMenu_Entry).w
	bhs.s	.action
	addq.b	#1,(SaveMenu_Entry).w
	moveq	#8,d0
.move:
	move.b	d0,(SaveMenu_MoveDir).w
	add.w	d0,(SaveMenu_WorldX).w
	move.b	#12,(SaveMenu_Moving).w
	move.b	#SaveMenu_LevelCount,(SaveMenu_Replay).w
	st	(SaveMenu_Dirty).w
	tst.b	(SaveMenu_Delete).w
	bne.s	.deleteMove
	sfx	sfx_SlotMachine
	rts
.deleteMove:
	sfx	sfx_TinyBumper
	rts

.action:
	tst.b	(SaveMenu_Delete).w
	bne.w	SaveMenu_ChooseDelete
	btst	#button_B,d4
	beq.s	.select
	move.b	#GameModeID_TitleScreen,(Game_Mode).w
	rts

.select:
	moveq	#0,d5
	move.b	(SaveMenu_Entry).w,d5
	beq.s	SaveMenu_NoSave
	cmpi.b	#9,d5
	beq.w	SaveMenu_StartDelete
	subq.w	#1,d5
	bsr.w	SaveMenu_GetSlot
	tst.b	save_status(a1)
	bpl.w	SaveMenu_UsedSlot

	; New file
	lea	(SaveMenu_Chars).w,a0
	move.b	(a0,d5.w),d0
	bsr.w	SaveMenu_ChangeChar
	lea	(SaveMenu_Chars).w,a0
	move.b	d0,(a0,d5.w)
	andi.b	#SaveMenu_Confirm,d4
	beq.s	SaveMenu_Return
	bsr.w	SaveSlot_Clear
	clr.b	save_status(a1)
	move.b	d0,save_player_mode(a1)
	bra.w	SaveMenu_LoadSlot

SaveMenu_Return:
	rts

SaveMenu_NoSave:
	move.b	(SaveMenu_NoSaveChar).w,d0
	bsr.w	SaveMenu_ChangeChar
	move.b	d0,(SaveMenu_NoSaveChar).w
	andi.b	#SaveMenu_Confirm,d4
	beq.s	SaveMenu_Return
	bsr.w	SaveMenu_ResetGame
	move.b	(SaveMenu_NoSaveChar).w,(Campaign_Character).w
	st	(Campaign_Character_Active).w
	clr.l	(Save_pointer).w
	move.b	#GameModeID_Level,(Game_Mode).w
	rts

SaveMenu_UsedSlot:
	moveq	#0,d6
	tst.b	save_status(a1)
	beq.s	.inProgress
	; Completed file: up and down pick an act to replay.
	move.b	(SaveMenu_Replay).w,d6
	btst	#button_up,d4
	beq.s	.down
	addq.b	#1,d6
	cmpi.b	#SaveMenu_LevelCount,d6
	bls.s	.changed
	moveq	#0,d6
	bra.s	.changed
.down:
	btst	#button_down,d4
	beq.s	.pick
	subq.b	#1,d6
	bpl.s	.changed
	moveq	#SaveMenu_LevelCount,d6
.changed:
	sfx	sfx_Switch
	move.b	d6,(SaveMenu_Replay).w
	st	(SaveMenu_Dirty).w
.pick:
	andi.b	#SaveMenu_Confirm,d4
	beq.s	SaveMenu_Return
	cmpi.b	#SaveMenu_LevelCount,d6
	bhs.s	SaveMenu_Return
	bsr.w	SaveMenu_LoadSlot
	moveq	#0,d0
	move.b	(SaveMenu_Replay).w,d0
	bsr.w	SaveMenu_GetLevel
	move.w	(a0),(Current_ZoneAndAct).w
	move.w	(a0),(Apparent_ZoneAndAct).w
	rts

.inProgress:
	andi.b	#SaveMenu_Confirm,d4
	beq.w	SaveMenu_Return

; a1 = slot
SaveMenu_LoadSlot:
	move.l	a1,-(sp)
	bsr.w	SaveMenu_ResetGame
	movea.l	(sp)+,a1
	move.l	a1,(Save_pointer).w
	move.b	save_player_mode(a1),(Campaign_Character).w
	st	(Campaign_Character_Active).w
	move.w	save_current_zone(a1),d0
	bsr.w	SaveMenu_FindLevel
	bsr.w	SaveMenu_GetLevel
	move.w	(a0),(Current_ZoneAndAct).w
	move.w	(a0),(Apparent_ZoneAndAct).w
	move.b	save_special_stage(a1),(Current_Special_Stage).w
	move.b	save_emeralds(a1),d0
	lea	(Got_Emeralds_array).w,a0
	moveq	#7-1,d1
.emerald:
	lsr.b	#1,d0
	bcc.s	.next
	st	(a0)
	addq.b	#1,(Emerald_count).w
.next:
	addq.w	#1,a0
	dbf	d1,.emerald
	tst.b	save_lives(a1)
	bne.s	.lives
	move.b	#3,save_lives(a1)
.lives:
	move.b	save_lives(a1),(Life_count).w
	move.b	save_continues(a1),(Continue_count).w
	bsr.w	SaveData_Write
	move.b	#GameModeID_Level,(Game_Mode).w
	rts

SaveMenu_ResetGame:
	moveq	#0,d0
	move.w	#emerald_hill_zone_act_1,(Current_ZoneAndAct).w
	move.w	#emerald_hill_zone_act_1,(Apparent_ZoneAndAct).w
	move.w	d0,(Current_Special_StageAndAct).w
	move.w	d0,(Got_Emerald).w
	move.l	d0,(Got_Emeralds_array).w
	move.l	d0,(Got_Emeralds_array+4).w
	move.b	d0,(Continue_count).w
	move.b	#3,(Life_count).w
	move.b	#3,(Life_count_2P).w
	move.w	d0,(Ring_count).w
	move.l	d0,(Timer).w
	move.l	d0,(Score).w
	move.w	d0,(Ring_count_2P).w
	move.l	d0,(Timer_2P).w
	move.l	d0,(Score_2P).w
	move.b	d0,(Last_star_pole_hit).w
	move.b	d0,(Last_star_pole_hit_2P).w
	move.b	d0,(Returning_From_SS).w
	move.b	d0,(Time_Over_flag).w
	move.b	d0,(Level_Inactive_flag).w
	move.w	d0,(Two_player_mode).w
	move.w	d0,(Two_player_mode_copy).w
	move.l	#5000,(Next_Extra_life_score).w
	move.l	#5000,(Next_Extra_life_score_2P).w
	rts

; d0 = character, d4 = input
SaveMenu_ChangeChar:
	btst	#button_up,d4
	beq.s	.down
	addq.b	#1,d0
	cmpi.b	#4,d0
	bls.s	.changed
	moveq	#0,d0
	bra.s	.changed
.down:
	btst	#button_down,d4
	beq.s	.done
	subq.b	#1,d0
	bpl.s	.changed
	moveq	#4,d0
.changed:
	sfx	sfx_Switch
.done:
	rts

; d5 = slot index -> a1 = slot
SaveMenu_GetSlot:
	move.w	d5,d0
	mulu.w	#save_size,d0
	lea	(Saved_data).w,a1
	adda.w	d0,a1
	rts

; d0 = zone and act -> d0 = index in SaveMenu_Levels
SaveMenu_FindLevel:
	lea	(SaveMenu_Levels).l,a0
	moveq	#0,d1
.loop:
	cmp.w	(a0),d0
	beq.s	.found
	lea	SaveMenu_LevelSize(a0),a0
	addq.w	#1,d1
	cmpi.w	#SaveMenu_LevelCount,d1
	blo.s	.loop
	moveq	#0,d1
.found:
	move.w	d1,d0
	rts

; d0 = level index -> a0 = entry
SaveMenu_GetLevel:
	andi.w	#$FF,d0
	mulu.w	#SaveMenu_LevelSize,d0
	lea	(SaveMenu_Levels).l,a0
	adda.w	d0,a0
	rts

; ---------------------------------------------------------------------------
; Delete
; ---------------------------------------------------------------------------

SaveMenu_StartDelete:
	andi.b	#SaveMenu_Confirm,d4
	beq.s	.done
	sfx	sfx_Starpost
	move.b	#1,(SaveMenu_Delete).w
	clr.b	(SaveMenu_DeleteAnim).w
.done:
	rts

SaveMenu_ChooseDelete:
	btst	#button_B,d4
	bne.w	SaveMenu_EndDelete
	andi.b	#SaveMenu_Confirm,d4
	beq.s	.done
	moveq	#0,d5
	move.b	(SaveMenu_Entry).w,d5
	cmpi.b	#9,d5
	beq.w	SaveMenu_EndDelete
	subq.w	#1,d5
	bsr.w	SaveMenu_GetSlot
	tst.b	save_status(a1)
	bmi.w	SaveMenu_EndDelete
	sfx	sfx_Starpost
	move.b	#2,(SaveMenu_Delete).w
.done:
	rts

SaveMenu_ConfirmDelete:
	btst	#button_right,d4
	bne.w	SaveMenu_EndDelete
	btst	#button_B,d4
	bne.w	SaveMenu_EndDelete
	btst	#button_left,d4
	beq.s	.done
	sfx	sfx_Explode
	moveq	#0,d5
	move.b	(SaveMenu_Entry).w,d5
	subq.w	#1,d5
	bsr.w	SaveMenu_GetSlot
	bsr.w	SaveSlot_Clear
	lea	(SaveMenu_Chars).w,a0
	clr.b	(a0,d5.w)
	bsr.w	SaveData_Write
	move.b	#SaveMenu_LevelCount,(SaveMenu_Replay).w
	st	(SaveMenu_Dirty).w
	bra.s	SaveMenu_EndDelete
.done:
	rts

SaveMenu_EndDelete:
	move.b	#3,(SaveMenu_Delete).w
	rts

SaveMenu_UpdateDelete:
	move.b	(SaveMenu_Delete).w,d0
	beq.s	.done
	cmpi.b	#3,d0
	beq.s	.return
	addq.b	#1,(SaveMenu_DeleteAnim).w
	move.w	(SaveMenu_WorldX).w,d0
	cmpi.b	#9,(SaveMenu_Entry).w
	bne.s	.follow
	subq.w	#8,d0
.follow:
	move.w	d0,(SaveMenu_DeleteX).w
	rts
.return:
	addq.w	#8,(SaveMenu_DeleteX).w
	cmpi.w	#$448,(SaveMenu_DeleteX).w
	blo.s	.done
	move.w	#$448,(SaveMenu_DeleteX).w
	clr.b	(SaveMenu_Delete).w
.done:
	rts

; ---------------------------------------------------------------------------
; Scrolling
; ---------------------------------------------------------------------------

SaveMenu_UpdateCamera:
	move.w	(SaveMenu_WorldX).w,d0
	move.w	d0,d1
	subi.w	#$120,d1
	bpl.s	.positive
	moveq	#0,d1
.positive:
	cmpi.w	#$2C0,d1
	bls.s	.clamped
	move.w	#$2C0,d1
.clamped:
	move.w	d1,(SaveMenu_CameraX).w
	sub.w	d1,d0
	neg.w	d1
	move.w	d1,(Horiz_Scroll_Buf).w
	clr.w	(Horiz_Scroll_Buf+2).w
	move.b	(SaveMenu_Entry).w,d1
	bne.s	.notNoSave
	addq.w	#8,d0
.notNoSave:
	cmpi.b	#9,d1
	bne.s	.notDelete
	subq.w	#8,d0
.notDelete:
	move.w	d0,(SaveMenu_CursorX).w
	rts

; ---------------------------------------------------------------------------
; Slot contents on the plane
; ---------------------------------------------------------------------------

SaveMenu_UpdateSlots:
	lea	(Saved_data).w,a4
	lea	(SaveMenu_Layout).l,a5
	moveq	#0,d5
.slot:
	; Card window
	lea	(MapUnc_SaveMenuNew).l,a0
	tst.b	save_status(a4)
	bmi.s	.window
	move.w	(SaveMenu_Frame).w,d0
	andi.w	#$C,d0
	mulu.w	#140/4,d0
	lea	(MapUnc_SaveMenuStatic).l,a0
	adda.w	d0,a0
.window:
	lea	$21A(a5),a1
	moveq	#10-1,d0
	moveq	#7-1,d1
	bsr.w	SaveMenu_CopyMap

	; Level label
	lea	$A1E(a5),a1
	move.w	#make_art_tile(ArtTile_Save_Misc+$12,0,1),(a1)+
	lea	(SaveMenu_TextBlank).l,a0
	tst.b	save_status(a4)
	bmi.s	.label
	beq.s	.level
	lea	(SaveMenu_TextClear).l,a0
	move.b	(SaveMenu_Entry).w,d0
	subq.b	#1,d0
	cmp.b	d5,d0
	bne.s	.label
	moveq	#0,d0
	move.b	(SaveMenu_Replay).w,d0
	cmpi.b	#SaveMenu_LevelCount,d0
	bhs.s	.label
	bra.s	.levelLabel
.level:
	move.w	save_current_zone(a4),d0
	bsr.w	SaveMenu_FindLevel
.levelLabel:
	bsr.w	SaveMenu_GetLevel
	lea	4(a0),a0
.label:
	bsr.w	SaveMenu_Text

	; Lives and continues
	lea	(SaveMenu_LivesMaps).l,a0
	tst.b	save_status(a4)
	bmi.s	.livesMap
	moveq	#0,d0
	move.b	save_player_mode(a4),d0
	lea	(SaveMenu_LivesIndex).l,a2
	move.b	(a2,d0.w),d0
	mulu.w	#30,d0
	adda.w	d0,a0
.livesMap:
	lea	$1220(a5),a1
	moveq	#3-1,d0
	moveq	#5-1,d1
	bsr.w	SaveMenu_CopyMap

	lea	$1226(a5),a1
	tst.b	save_status(a4)
	bpl.s	.digits
	moveq	#5-1,d0
.blank:
	move.l	#$80008000,(a1)
	lea	$100(a1),a1
	dbf	d0,.blank
	bra.s	.next
.digits:
	move.b	save_lives(a4),d0
	bsr.w	SaveMenu_Digits
	lea	$1526(a5),a1
	move.b	save_continues(a4),d0
	bsr.w	SaveMenu_Digits
.next:
	lea	save_size(a4),a4
	lea	$1A(a5),a5
	addq.w	#1,d5
	cmpi.w	#save_slot_count,d5
	blo.w	.slot

	rts

; Copy 64 columns of the layout into the plane buffer, starting just left of
; the camera.
SaveMenu_FillPlane:
	move.w	(SaveMenu_CameraX).w,d0
	lsr.w	#3,d0
	subq.w	#4,d0
	move.w	d0,(SaveMenu_PlaneCol).w
	moveq	#64-1,d6
.loop:
	bsr.s	SaveMenu_CopyColumn
	addq.w	#1,d0
	dbf	d6,.loop
	st	(SaveMenu_Upload).w
	rts

SaveMenu_ScrollPlane:
	move.w	(SaveMenu_CameraX).w,d1
	lsr.w	#3,d1
	subq.w	#4,d1
	move.w	(SaveMenu_PlaneCol).w,d0
	cmp.w	d1,d0
	beq.s	.done
	st	(SaveMenu_Upload).w
	bgt.s	.left
.right:
	move.w	d0,d2
	addi.w	#64,d0
	bsr.s	SaveMenu_CopyColumn
	move.w	d2,d0
	addq.w	#1,d0
	cmp.w	d1,d0
	bne.s	.right
	bra.s	.store
.left:
	subq.w	#1,d0
	bsr.s	SaveMenu_CopyColumn
	cmp.w	d1,d0
	bne.s	.left
.store:
	move.w	d0,(SaveMenu_PlaneCol).w
.done:
	rts

; d0 = layout column
SaveMenu_CopyColumn:
	movem.l	d0-d2,-(sp)
	move.w	d0,d1
	andi.w	#$7F,d0
	add.w	d0,d0
	lea	(SaveMenu_Layout).l,a0
	adda.w	d0,a0
	andi.w	#$3F,d1
	add.w	d1,d1
	lea	(SaveMenu_Plane).l,a1
	adda.w	d1,a1
	moveq	#28-1,d2
.loop:
	move.w	(a0),(a1)
	lea	$100(a0),a0
	lea	$80(a1),a1
	dbf	d2,.loop
	movem.l	(sp)+,d0-d2
	rts

; Animate the static on the visible files that are in use.
SaveMenu_AnimateStatic:
	move.w	(SaveMenu_Frame).w,d0
	andi.w	#$C,d0
	mulu.w	#140/4,d0
	lea	(MapUnc_SaveMenuStatic).l,a3
	adda.w	d0,a3
	lea	(Saved_data).w,a4
	moveq	#13,d5
	moveq	#save_slot_count-1,d6
.slot:
	tst.b	save_status(a4)
	bmi.s	.next
	move.w	d5,d0
	sub.w	(SaveMenu_PlaneCol).w,d0
	cmpi.w	#-10,d0
	ble.s	.next
	cmpi.w	#64,d0
	bge.s	.next
	movea.l	a3,a0
	move.w	d5,d0
	add.w	d0,d0
	lea	(SaveMenu_Layout+$200).l,a1
	adda.w	d0,a1
	moveq	#7-1,d4
.row:
	moveq	#0,d3
.col:
	move.w	(a0)+,d1
	move.w	d1,(a1)+
	move.w	d5,d2
	add.w	d3,d2
	move.w	d2,d0
	sub.w	(SaveMenu_PlaneCol).w,d0
	cmpi.w	#64,d0
	bhs.s	.skip
	andi.w	#$3F,d2
	add.w	d2,d2
	moveq	#7-1,d0
	sub.w	d4,d0
	lsl.w	#7,d0
	add.w	d0,d2
	lea	(SaveMenu_Plane+$100).l,a2
	move.w	d1,(a2,d2.w)
.skip:
	addq.w	#1,d3
	cmpi.w	#10,d3
	blo.s	.col
	lea	$100-20(a1),a1
	dbf	d4,.row
	st	(SaveMenu_Upload).w
.next:
	lea	save_size(a4),a4
	addi.w	#13,d5
	dbf	d6,.slot
	rts

; d0 = value, a1 = destination
SaveMenu_Digits:
	andi.l	#$FF,d0
	cmpi.w	#99,d0
	bls.s	.ok
	moveq	#99,d0
.ok:
	divu.w	#10,d0
	lea	(SaveMenu_DigitTiles).l,a0
	move.w	d0,d1
	lsl.w	#2,d1
	bne.s	.tens
	moveq	#40,d1
.tens:
	move.w	(a0,d1.w),(a1)
	move.w	2(a0,d1.w),$100(a1)
	swap	d0
	lsl.w	#2,d0
	move.w	(a0,d0.w),2(a1)
	move.w	2(a0,d0.w),$102(a1)
	rts

SaveMenu_VInt:
	tst.b	(SaveMenu_Upload).w
	beq.s	.done
	clr.b	(SaveMenu_Upload).w
	dma68kToVDP SaveMenu_Plane,VRAM_Plane_A_Name_Table,28*$80,VRAM
.done:
	rts

; ---------------------------------------------------------------------------
; Zone preview for the selected file
; ---------------------------------------------------------------------------

; Icon ids: 0-10 zones, 11-12 Sonic finish cards, 13-16 Knuckles and Tails portraits.
SaveMenu_GetIcon:
	moveq	#0,d5
	move.b	(SaveMenu_Entry).w,d5
	subq.w	#1,d5
	bcs.s	.none
	cmpi.w	#save_slot_count,d5
	bhs.s	.none
	bsr.w	SaveMenu_GetSlot
	move.b	save_status(a1),d1
	bmi.s	.none
	beq.s	.level
	moveq	#0,d0
	move.b	(SaveMenu_Replay).w,d0
	cmpi.b	#SaveMenu_LevelCount,d0
	blo.s	.zone
	moveq	#0,d0
	move.b	save_player_mode(a1),d0
	lea	(SaveMenu_FinishIndex).l,a0
	move.b	(a0,d0.w),d0
	cmpi.b	#2,d1
	blo.s	.done
	addq.w	#1,d0
.done:
	rts
.level:
	move.w	save_current_zone(a1),d0
	bsr.w	SaveMenu_FindLevel
.zone:
	bsr.w	SaveMenu_GetLevel
	moveq	#0,d0
	move.b	2(a0),d0
	rts
.none:
	moveq	#-1,d0
	rts

SaveMenu_UpdateIcon:
	bsr.s	SaveMenu_GetIcon
	tst.w	d0
	bmi.s	.done
	cmp.w	(SaveMenu_Icon).w,d0
	beq.s	.done
	move.w	d0,(SaveMenu_Icon).w
	move.w	d0,d4
	lea	(Pal_SaveMenuIcons).l,a0
	lsl.w	#5,d0
	adda.w	d0,a0
	lea	(Normal_palette_line4).w,a1
	moveq	#bytesToLcnt($20),d0
.pal:
	move.l	(a0)+,(a1)+
	dbf	d0,.pal

	lea	(ArtUnc_SaveMenuZones).l,a0
	cmpi.w	#11,d4
	blo.s	.dma
	subi.w	#13,d4
	bmi.s	.done
	lea	(ArtUnc_SaveMenuPortraits).l,a0
.dma:
	mulu.w	#$8C0,d4
	move.l	a0,d1
	add.l	d4,d1
	move.w	#tiles_to_bytes(ArtTile_Save_Icon),d2
	move.w	#$8C0/2,d3
	jmp	(QueueDMATransfer).l
.done:
	rts

SaveMenu_FlickerEmeralds:
	lea	(Normal_palette_line3+2).w,a0
	moveq	#15-1,d0
	addq.b	#1,(SaveMenu_Flicker).w
	cmpi.b	#3,(SaveMenu_Flicker).w
	bhs.s	.flash
	lea	(Pal_SaveMenuEmeralds).l,a1
.loop:
	move.w	(a1)+,(a0)+
	dbf	d0,.loop
	rts
.flash:
	clr.b	(SaveMenu_Flicker).w
.white:
	move.w	#$EEE,(a0)+
	dbf	d0,.white
	rts

; ---------------------------------------------------------------------------
; Sprites
; ---------------------------------------------------------------------------

SaveMenu_BuildSprites:
	lea	(Sprite_Table).w,a6
	moveq	#0,d7

	moveq	#3,d0
	move.w	#$120,d1
	move.w	#$14C,d2
	bsr.w	SaveMenu_DrawFrame

	btst	#2,(SaveMenu_Frame+1).w
	beq.s	.noCursor
	move.w	(SaveMenu_CursorX).w,d1
	moveq	#2,d0
	cmpi.w	#$F0,d1
	blo.s	.cursor
	cmpi.w	#$148,d1
	bhi.s	.cursor
	moveq	#1,d0
.cursor:
	move.w	#$E2,d2
	bsr.w	SaveMenu_DrawFrame
.noCursor:

	; Delete Robotnik and his sign
	moveq	#$D,d0
	moveq	#8,d6
	move.b	(SaveMenu_Delete).w,d3
	beq.s	.robotnik
	cmpi.b	#3,d3
	beq.s	.robotnik
	moveq	#0,d4
	move.b	(SaveMenu_DeleteAnim).w,d4
	move.w	d4,d6
	lsr.w	#2,d6
	andi.w	#3,d6
	addq.w	#8,d6
	cmpi.b	#2,d3
	bne.s	.anim
	moveq	#$C,d6
.anim:
	divu.w	#6,d4
	andi.l	#$FFFF,d4
	divu.w	#14,d4
	swap	d4
	lea	(SaveMenu_DeleteFrames).l,a0
	move.b	(a0,d4.w),d0
.robotnik:
	move.w	(SaveMenu_DeleteX).w,d1
	sub.w	(SaveMenu_CameraX).w,d1
	move.w	#$D8,d2
	bsr.w	SaveMenu_DrawFrame
	move.w	d6,d0
	bsr.w	SaveMenu_DrawFrame

	; No Save character
	moveq	#0,d0
	move.b	(SaveMenu_NoSaveChar).w,d0
	lea	(SaveMenu_CharFrames).l,a0
	move.b	(a0,d0.w),d0
	move.w	#$B0,d1
	sub.w	(SaveMenu_CameraX).w,d1
	move.w	#$C8,d2
	bsr.w	SaveMenu_DrawFrame
	tst.b	(SaveMenu_Entry).w
	bne.s	.slots
	bsr.w	SaveMenu_CanChoose
	bne.s	.slots
	moveq	#$F,d0
	bsr.w	SaveMenu_DrawFrame

.slots:
	lea	(Saved_data).w,a4
	lea	(SaveMenu_Chars).w,a5
	move.w	#$110,d1
	sub.w	(SaveMenu_CameraX).w,d1
	move.w	#$108,d2
	moveq	#0,d5
.slot:
	cmpi.w	#$40,d1
	blt.w	.nextSlot
	cmpi.w	#$200,d1
	bgt.w	.nextSlot
	moveq	#0,d0
	move.b	(a5,d5.w),d0
	lea	(SaveMenu_CharFrames).l,a0
	move.b	(a0,d0.w),d0
	bsr.w	SaveMenu_DrawFrame

	move.b	(SaveMenu_Entry).w,d0
	subq.b	#1,d0
	cmp.b	d5,d0
	bne.s	.emeralds
	tst.b	save_status(a4)
	bpl.s	.used
	bsr.w	SaveMenu_CanChoose
	bne.s	.emeralds
	moveq	#$F,d0
	bsr.w	SaveMenu_DrawFrame
	bra.s	.emeralds
.used:
	beq.s	.icon
	bsr.w	SaveMenu_CanChoose
	bne.s	.icon
	moveq	#$1A,d0
	subq.w	#8,d2
	bsr.w	SaveMenu_DrawFrame
	addq.w	#8,d2
.icon:
	move.w	(SaveMenu_Icon).w,d3
	moveq	#$17,d0
	cmpi.w	#11,d3
	blo.s	.drawIcon
	moveq	#$23,d0
	cmpi.w	#13,d3
	bhs.s	.drawIcon
	move.w	d3,d0
	addi.w	#$18-11,d0
.drawIcon:
	bsr.w	SaveMenu_DrawFrame

.emeralds:
	tst.b	save_status(a4)
	bmi.s	.nextSlot
	move.b	save_emeralds(a4),d6
	moveq	#$10,d4
.emerald:
	lsr.b	#1,d6
	bcc.s	.nextEmerald
	move.w	d4,d0
	bsr.w	SaveMenu_DrawFrame
.nextEmerald:
	addq.w	#1,d4
	cmpi.w	#$17,d4
	blo.s	.emerald

.nextSlot:
	lea	save_size(a4),a4
	addi.w	#$68,d1
	addq.w	#1,d5
	cmpi.w	#save_slot_count,d5
	blo.w	.slot

	tst.w	d7
	bne.s	.end
	clr.l	(a6)+
	clr.l	(a6)+
	rts
.end:
	clr.b	-5(a6)
	rts

; Returns Z set when the up/down arrows should be shown.
SaveMenu_CanChoose:
	move.b	(SaveMenu_Moving).w,d0
	or.b	(SaveMenu_Delete).w,d0
	bne.s	.done
	btst	#4,(SaveMenu_Frame+1).w
	seq	d0
	tst.b	d0
.done:
	rts

; d0 = frame, d1 = x, d2 = y. Preserves d1, d2, d4-d6.
SaveMenu_DrawFrame:
	movem.l	d3-d4,-(sp)
	andi.w	#$FF,d0
	add.w	d0,d0
	lea	(Map_SaveMenu).l,a0
	move.w	(a0,d0.w),d0
	adda.w	d0,a0
	move.w	(a0)+,d3
	subq.w	#1,d3
	bmi.s	.done
.piece:
	cmpi.w	#80,d7
	bhs.s	.done
	move.w	4(a0),d4
	add.w	d1,d4
	cmpi.w	#$60,d4
	ble.s	.skip
	cmpi.w	#$1C0,d4
	bge.s	.skip
	move.b	(a0),d0
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a6)+
	move.b	1(a0),(a6)+
	addq.w	#1,d7
	move.b	d7,(a6)+
	move.w	2(a0),d0
	addi.w	#make_art_tile(ArtTile_Save_Misc,0,1),d0
	move.w	d0,(a6)+
	move.w	d4,(a6)+
.skip:
	addq.w	#6,a0
	dbf	d3,.piece
.done:
	movem.l	(sp)+,d3-d4
	rts

; ---------------------------------------------------------------------------
; Data
; ---------------------------------------------------------------------------

; Character index -> mapping frame. 4 is Knuckles & Tails.
SaveMenu_CharFrames:	dc.b 4,5,6,7,$24
SaveMenu_LivesIndex:	dc.b 1,1,2,3,3
SaveMenu_FinishIndex:	dc.b 11,11,15,13,13
SaveMenu_DeleteFrames:	dc.b $D,$E,$D,$E,$D,$E,$D,$E,$D,$E,$D,$D,$D,$D
	even

	save
	codepage SAVEMENU
	charset '0','9',$10
	charset 'A','Z',$1E
	charset ' ',0
	restore

saveText macro str
	save
	codepage SAVEMENU
	dc.b str,$FF
	restore
	endm

SaveMenu_TextNo:	saveText "NO"
SaveMenu_TextSave:	saveText "SAVE"
SaveMenu_TextDelete:	saveText "DELETE"
SaveMenu_TextBlank:	saveText "     "
SaveMenu_TextClear:	saveText "CLEAR"
	even

saveLevel macro level,icon,str
	dc.w level
	dc.b icon,0
	saveText str
	endm

SaveMenu_Levels:
	saveLevel emerald_hill_zone_act_1,0,"EHZ 1"
	saveLevel emerald_hill_zone_act_2,0,"EHZ 2"
	saveLevel chemical_plant_zone_act_1,1,"CPZ 1"
	saveLevel chemical_plant_zone_act_2,1,"CPZ 2"
	saveLevel aquatic_ruin_zone_act_1,2,"ARZ 1"
	saveLevel aquatic_ruin_zone_act_2,2,"ARZ 2"
	saveLevel casino_night_zone_act_1,3,"CNZ 1"
	saveLevel casino_night_zone_act_2,3,"CNZ 2"
	saveLevel hill_top_zone_act_1,4,"HTZ 1"
	saveLevel hill_top_zone_act_2,4,"HTZ 2"
	saveLevel mystic_cave_zone_act_1,5,"MCZ 1"
	saveLevel mystic_cave_zone_act_2,5,"MCZ 2"
	saveLevel oil_ocean_zone_act_1,6,"OOZ 1"
	saveLevel oil_ocean_zone_act_2,6,"OOZ 2"
	saveLevel metropolis_zone_act_1,7,"MTZ 1"
	saveLevel metropolis_zone_act_2,7,"MTZ 2"
	saveLevel metropolis_zone_act_3,7,"MTZ 3"
	saveLevel sky_chase_zone_act_1,8,"SCZ  "
	saveLevel wing_fortress_zone_act_1,9,"WFZ  "
	saveLevel death_egg_zone_act_1,10,"DEZ  "
	if *-SaveMenu_Levels<>SaveMenu_LevelCount*SaveMenu_LevelSize
		fatal "SaveMenu_Levels has the wrong size."
	endif

saveTile function t,make_art_tile(ArtTile_Save_Extra+t,1,1)

SaveMenu_DigitTiles:
	dc.w saveTile($46),saveTile($47)
	dc.w saveTile($48),saveTile($49)
	dc.w saveTile($4A),saveTile($4B)
	dc.w saveTile($4C),saveTile($4D)
	dc.w saveTile($4E),saveTile($4F)
	dc.w saveTile($50),saveTile($51)
	dc.w saveTile($52),saveTile($53)
	dc.w saveTile($54),saveTile($55)
	dc.w saveTile($56),saveTile($57)
	dc.w saveTile($58),saveTile($59)
	dc.w $8000,$8000

saveLives macro head,body
	dc.w saveTile(head),saveTile(head+2),saveTile($5A)
	dc.w saveTile(head+1),saveTile(head+3),saveTile($5B)
	dc.w saveTile(body),saveTile(body+3),make_art_tile(0,1,1)
	dc.w saveTile(body+1),saveTile(body+4),saveTile($5A)
	dc.w saveTile(body+2),saveTile(body+5),saveTile($5B)
	endm

SaveMenu_LivesMaps:
	dc.w [15]$8000
	saveLives $6E,$5C	; Sonic
	saveLives $72,$62	; Tails
	saveLives $76,$68	; Knuckles

	include "SaveMenu/Mappings.asm"

MapUnc_SaveMenuNew:	binclude "SaveMenu/maps/NEW.bin"
MapUnc_SaveMenuStatic:	binclude "SaveMenu/maps/Static.bin"
MapEni_SaveMenuBG:	binclude "SaveMenu/maps/MenuBG.bin"
	even
MapEni_SaveMenuLayout:	binclude "SaveMenu/maps/Layout.bin"
	even

Pal_SaveMenuBG:		binclude "SaveMenu/palettes/BG.bin"
Pal_SaveMenuChars:	binclude "SaveMenu/palettes/Chars.bin"
Pal_SaveMenuEmeralds:	binclude "SaveMenu/palettes/Emeralds.bin"

Pal_SaveMenuIcons:
	binclude "SaveMenu/previews/ZonePalettes.bin"
	binclude "SaveMenu/palettes/FinishCards.bin"
	binclude "SaveMenu/palettes/Portraits.bin"

ArtKos_SaveMenuBG:	binclude "SaveMenu/art/MenuBG.bin"
	even
ArtKos_SaveMenuMisc:	binclude "SaveMenu/art/Misc.bin"
	even
ArtKos_SaveMenuExtra:	binclude "SaveMenu/art/Extra.bin"
	even
ArtUnc_SaveMenuZones:	binclude "SaveMenu/previews/ZoneArt.bin"
ArtUnc_SaveMenuPortraits: binclude "SaveMenu/art/Portraits.bin"
	even
