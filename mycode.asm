.MODEL SMALL 


;================STACK SAVE==============
SAVE_STATE MACRO
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
ENDM

LOAD_STATE MACRO
    POP DX
    POP CX
    POP BX
    POP AX
ENDM

;===============PRINT====================
PRINT_CHAR MACRO char
    SAVE_STATE
    MOV AH, 2
    MOV DX, char
    INT 21h
    LOAD_STATE
ENDM

PRINT_LINE MACRO line
    SAVE_STATE
    MOV AH, 9
    LEA DX, line
    INT 21h
    LOAD_STATE
ENDM

NEW_LINE MACRO
    PRINT_CHAR 10
    PRINT_CHAR 13
ENDM

;============PRINT NUMBERS=============
PRINT_NUM MACRO num
    SAVE_STATE
    
    MOV AL, num
    MOV AH, 0
    MOV BL, 10
    DIV BL
    
    ; Tens in AL
    ADD AL, 30h
    MOV DL, AL
    PUSH AX          ; Save AX because AH contains remainder
    MOV AH, 2
    INT 21h
    POP AX           ; Restore AX
    
    ; Ones in AH
    MOV AL, AH
    ADD AL, 30h
    MOV DL, AL
    MOV AH, 2
    INT 21h
    
    LOAD_STATE
ENDM

CLEAR_SCREEN MACRO
    SAVE_STATE
    MOV AX, 3
    INT 10h
    LOAD_STATE
ENDM

SET_CURSOR MACRO row, col
    SAVE_STATE
    MOV AH, 2
    MOV BH, 0
    MOV DH, row
    MOV DL, col
    INT 10h
    LOAD_STATE
ENDM

;=============INPUT======================
INPUT_ONE MACRO
    MOV AH, 1
    INT 21h
ENDM

INPUT_TWO MACRO var
    SAVE_STATE
    
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    MOV BL, 10
    MUL BL
    MOV var, AL
    
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    ADD var, AL
    
    LOAD_STATE
ENDM

.STACK 100H

.DATA

; ==============MENU===================
header  dw  "========== DIGITAL CLOCK ==========$"
choice1 dw  "1) Real Time Display$"
choice2 dw  "2) Alarm System$"
choice3 dw  "3) Stopwatch $"
choice4 dw  "4) Timer $"
choice0 dw  "0) Exit $"
prompt  dw  "Select Option: $"


; =============1) Real Time=============
header1 dw  "========== REAL TIME ==========$"
toggle_msg  dw  "PRESS T to toggle between 12H/24H $"
set_msg dw  "PRESS S to Set Time $"
time_set_msg dw "Time set successfully! Press any key to continue...$"

set_h   dw  "Set Hours: $"
set_m   dw  "Set Mins : $"
set_s   dw  "Set Secs : $"

hour    db  0
mins    db  0
secs    db  0

is_24h_mode db  1       ; 1 for 24H, 0 for 12H
am_pm   dw  'A'         ; 'A' for AM, 'P' for PM
display_hour db  0      ; Temporary variable for display

colon   dw  ':'
am_str  dw  ' AM$'
pm_str  dw  ' PM$'
prev_tick   dw  0      ; previous BIOS tick (low word)
curr_tick   dw  0      ; current BIOS tick (low word)
tick_accum  db  0      ; counts ~18 ticks -> 1 second
ticks_per_second db 1 ; adjustable threshold (18 ~ real 1s)

; =============ALARM SYSTEM=============
alarm_header dw "========== ALARM SYSTEM ==========$"
alarm_menu1 dw "1) Set Alarm$"
alarm_menu2 dw "2) View Alarms$"
alarm_menu0 dw "0) Back to Main Menu$"

; Alarm data structures (3 alarms max)
alarm_hour    db 0, 0, 0      ; Hours for 3 alarms
alarm_minute  db 0, 0, 0      ; Minutes for 3 alarms
alarm_second  db 0, 0, 0      ; Seconds for 3 alarms
alarm_active  db 0, 0, 0      ; 1 if alarm is set, 0 if not

alarm_set_msg dw "Set Alarm (1-3): $"
alarm_h_msg   dw "Set Alarm Hour: $"
alarm_m_msg   dw "Set Alarm Minute: $"
alarm_s_msg   dw "Set Alarm Second: $"
alarm_success dw "Alarm set successfully!$"
alarm_triggered dw "*** ALARM TRIGGERED ***$"
alarm_no_alarms dw "No alarms set.$"
press_any_key dw "Press any key to continue...$"

current_alarm db 0             ; Currently selected alarm (1-3)

; =============TIMER=====================
timer_header dw "========== TIMER ==========$"
timer_menu1 dw "1) Set Timer$"
timer_menu2 dw "2) Start Timer$"
timer_menu0 dw "0) Back to Main Menu$"

timer_hour   db 0
timer_minute db 0
timer_second db 0
timer_running db 0    ; 1 if timer is running, 0 if stopped
timer_paused db 0
timer_finished db 0   ; 1 if timer has finished, 0 if not

timer_set_msg dw "Set Timer Duration:$"
timer_h_msg dw "Hours (0-23): $"
timer_m_msg dw "Minutes (0-59): $"
timer_s_msg dw "Seconds (0-59): $"
timer_start_msg dw "Timer started! Press P to pause/resume, C to cancel...$"
timer_finish_msg dw "*** TIMER FINISHED! ***$"
timer_success_msg dw "Timer set successfully!$"
timer_not_set_msg dw "Set timer first...$"
timer_reset_msg dw "Timer reset to 00:00:00$"
timer_current_msg dw "Current Timer: $"
timer_duration_msg dw "Duration: $"
timer_pause_msg dw "**Timer PAUSED!**$"
timer_cancel_msg dw "Timer cancelled! Returning to main menu...$"
timer_control_msg dw "Press P to pause/resume, C to cancel...$"

; =============STOPWATCH=====================
stopwatch_header dw "========== STOPWATCH ==========$"
stopwatch_menu1 dw "1) Start/Resume Stopwatch$"
stopwatch_menu2 dw "2) Pause Stopwatch$"
stopwatch_menu3 dw "3) Reset Stopwatch$"
stopwatch_menu4 dw "4) Lap Time$"
stopwatch_menu5 dw "5) View Lap Times$"
stopwatch_menu0 dw "0) Back to Main Menu$"

stopwatch_start_msg dw "Stopwatch started! Use menu options below...$"
stopwatch_pause_msg dw "Stopwatch paused! Use menu options below...$"
stopwatch_running_msg dw "Stopwatch is running! Use menu options below...$"
stopwatch_reset_msg dw "Stopwatch reset to 00:00:00$"
stopwatch_lap_msg dw "Lap time recorded!$"
stopwatch_lap1_msg dw "Lap 1 time recorded!$"
stopwatch_lap2_msg dw "Lap 2 time recorded!$"
stopwatch_no_laps_msg dw "No lap times recorded.$"
stopwatch_lap_header dw "Lap Times:$"
stopwatch_max_laps_msg dw "Maximum laps reached!$"
stopwatch_current_time_msg dw "Current Time: $"
stopwatch_running_menu1 dw "1) Pause/Resume Stopwatch$"
stopwatch_running_menu2 dw "2) Record Lap Time$"
stopwatch_running_menu3 dw "3) Reset Lap Time$"
stopwatch_running_menu4 dw "4) Reset Stopwatch$"
stopwatch_running_menu5 dw "5) View Lap Times$"
stopwatch_running_menu0 dw "0) Stop Stopwatch$"
stopwatch_lap_reset_msg dw "Lap times cleared!$"

; Stopwatch data structures
stopwatch_hour   db 0
stopwatch_minute db 0
stopwatch_second db 0
stopwatch_running db 0    ; 1 if running, 0 if stopped
stopwatch_paused db 0     ; 1 if paused, 0 if running
stopwatch_lap_count db 0 ; Number of laps recorded (0-2)

; Lap time storage (max 2 laps)
lap_hour    db 0, 0      ; Hours for 2 laps
lap_minute  db 0, 0      ; Minutes for 2 laps  
lap_second  db 0, 0      ; Seconds for 2 laps


.CODE
MAIN PROC

MOV AX,@DATA
MOV DS,AX

;=============MENU SCREEN=================
MAIN_MENU:

    PRINT_LINE header
    NEW_LINE
    NEW_LINE

    PRINT_LINE choice1
    NEW_LINE 
    PRINT_LINE choice2
    NEW_LINE
    PRINT_LINE choice3
    NEW_LINE
    PRINT_LINE choice4
    NEW_LINE
    PRINT_LINE choice0
    NEW_LINE
    
    ; INPUT CHOICE
    NEW_LINE
    PRINT_LINE prompt
    INPUT_ONE
    NEW_LINE

    CMP AL, '0'
    JE  EXIT
    
    CMP AL, '1'
    JE  REAL_TIME
    
    CMP AL, '2'
    JE  ALARM_SYSTEM

    CMP AL, '3'
    JE  STOPWATCH

    CMP AL, '4'
    JE  TIMER
    
    JMP MAIN_MENU

REAL_TIME:
    CLEAR_SCREEN
    PRINT_LINE header1
    NEW_LINE
    
    PRINT_LINE toggle_msg
    NEW_LINE
    
    PRINT_LINE set_msg
    NEW_LINE
    
    PRINT_LINE choice0
    NEW_LINE
    NEW_LINE
    
    CALL GET_TICKS
    MOV AX, curr_tick
    MOV prev_tick, AX
    MOV tick_accum, 0
    SET_CURSOR 8, 30
    CALL DISPLAY_TIME

REAL_TIME_LOOP:
    ; --- Keyboard poll (non-blocking) ---
    MOV AH, 1
    INT 16h
    JZ  CHECK_TIME    ; no key, move to timing
    ; key available
    MOV AH, 0
    INT 16h
    ; AL holds ASCII (for letters) or scan/ASCII combined if extended; we only care simple keys
    CMP AL, '0'
    JE  RT_EXIT_MENU
    CMP AL, 'T'
    JE  DO_TOGGLE
    CMP AL, 't'
    JE  DO_TOGGLE
    CMP AL, 'S'
    JE  DO_SET
    CMP AL, 's'
    JE  DO_SET
    JMP CHECK_TIME

DO_TOGGLE:
    MOV AL, is_24h_mode
    XOR AL, 1
    MOV is_24h_mode, AL
    ; Redisplay immediately after toggle
    SET_CURSOR 8, 30
    CALL DISPLAY_TIME
    JMP CHECK_TIME

DO_SET:
    CALL SET_TIME
    ; Re-initialize tick base after setting time
    CALL GET_TICKS
    MOV AX, curr_tick
    MOV prev_tick, AX
    MOV tick_accum, 0
    SET_CURSOR 8, 30
    CALL DISPLAY_TIME
    JMP REAL_TIME_LOOP

RT_EXIT_MENU:
    CLEAR_SCREEN
    JMP MAIN_MENU

CHECK_TIME:
    ; --- Timing based on BIOS tick counter ---
    CALL GET_TICKS
    MOV AX, curr_tick
    CMP AX, prev_tick
    JE  REAL_TIME_LOOP          ; no new tick yet
    ; one (or more) ticks passed
    MOV prev_tick, AX
    ; accumulate ticks (~18 per second)
    MOV AL, tick_accum
    INC AL
    MOV tick_accum, AL
    MOV BL, ticks_per_second
    CMP AL, BL
    JB  REAL_TIME_LOOP          ; not a full second yet
    ; one second elapsed
    MOV tick_accum, 0
    CALL INCREMENT_TIME
    CALL CHECK_ALARMS
    SET_CURSOR 8, 30
    CALL DISPLAY_TIME
    JMP REAL_TIME_LOOP
 
EXIT:               
MOV AX,4C00H
INT 21H

MAIN ENDP

;==============PROCEDURES================
GET_TICKS PROC
    SAVE_STATE
    
    MOV AH, 00h
    INT 1Ah             ; BIOS function call er interrupt
    MOV curr_tick, DX   ; System er second DH theke curr_ticks e store kore rakhtesi
    
    LOAD_STATE
    RET
GET_TICKS ENDP

; Print space + AM/PM designator (am_pm holds 'A' or 'P')
AMPM_PRINT PROC
    SAVE_STATE
    
    PRINT_CHAR ' '
    PRINT_CHAR am_pm
    PRINT_CHAR 'M'
    
    LOAD_STATE
    RET
AMPM_PRINT ENDP

DISPLAY_TIME PROC
    SAVE_STATE
    
    ; Get current hour for display
    MOV AL, hour
    MOV display_hour, AL
    
    ; Handle 12H format conversion
    MOV BL, is_24h_mode
    CMP BL, 0
    JNE DISPLAY_24H_FORMAT
    
    ; 12H format conversion
    CMP AL, 0
    JNE CHECK_AFTERNOON
    ; 0 hour = 12 AM
    MOV display_hour, 12
    MOV am_pm, 'A'
    JMP DISPLAY_TIME_FORMATTED
    
    CHECK_AFTERNOON:
    CMP AL, 12
    JL  MORNING_TIME
    ; PM time
    MOV am_pm, 'P'
    CMP AL, 12
    JE  DISPLAY_TIME_FORMATTED  ; 12 PM stays 12
    SUB AL, 12
    MOV display_hour, AL
    JMP DISPLAY_TIME_FORMATTED
    
    MORNING_TIME:
    MOV am_pm, 'A'
    JMP DISPLAY_TIME_FORMATTED
    
    DISPLAY_24H_FORMAT:
    ; No conversion needed for 24H format
    
    DISPLAY_TIME_FORMATTED:
    ; Display hours
    PRINT_NUM display_hour
    
    ; Display colon
    PRINT_CHAR colon
    
    ; Display minutes
    PRINT_NUM mins
    
    ; Display colon  
    PRINT_CHAR colon
    
    ; Display seconds
    PRINT_NUM secs
    
    ; Display AM/PM if in 12H mode, else clear leftover text
    MOV BL, is_24h_mode
    CMP BL, 0
    JE  SHOW_AMPM
    ; 24H mode: print 3 spaces to clear AM/PM
    MOV AH,2
    MOV DL,' '
    INT 21h
    INT 21h
    INT 21h
    JMP DISPLAY_TIME_END
SHOW_AMPM:
    CALL AMPM_PRINT
DISPLAY_TIME_END:
    LOAD_STATE
    RET
DISPLAY_TIME ENDP

INCREMENT_TIME PROC
    SAVE_STATE
    
    ; Increment seconds first
    MOV AL, secs
    INC AL
    MOV secs, AL
    
    ; Check if seconds overflow (>= 60)
    CMP AL, 60
    JL  INCREMENT_TIME_END
    
    ; Reset seconds to 0 and increment minutes
    MOV secs, 0
    MOV AL, mins
    INC AL
    MOV mins, AL
    
    ; Check if minutes overflow (>= 60)
    CMP AL, 60
    JL  INCREMENT_TIME_END
    
    ; Reset minutes to 0 and increment hours
    MOV mins, 0
    MOV AL, hour
    INC AL
    MOV hour, AL
    
    ; Check if hours overflow (>= 24)
    CMP AL, 24
    JL  INCREMENT_TIME_END
    
    ; Reset hours to 0
    MOV hour, 0
    
    INCREMENT_TIME_END:
    LOAD_STATE
    RET
INCREMENT_TIME ENDP

SIMPLE_DELAY PROC
    SAVE_STATE
    
    ; Simple delay for emu8086 - adjust CX value for timing
    MOV CX, 5000     ; Outer loop count (adjust as needed)
    OUTER_DELAY:
        PUSH CX
        MOV CX, 1000     ; Inner loop count  
        INNER_DELAY:
            NOP
            NOP
            NOP
            LOOP INNER_DELAY
        POP CX
        LOOP OUTER_DELAY
    
    LOAD_STATE
    RET
SIMPLE_DELAY ENDP

DELAY_ONE_SECOND PROC
    SAVE_STATE
    
    ; Use system timer for more accurate 1-second delay
    ; This creates multiple nested loops for better timing
    MOV CX, 15       ; Outer loop (increase for slower systems)
    DELAY_OUTER:
        PUSH CX
        MOV CX, 0FFFFh   ; Middle loop
        DELAY_MIDDLE:
            PUSH CX
            MOV CX, 100      ; Inner loop
            DELAY_INNER:
                NOP
                NOP
                LOOP DELAY_INNER
            POP CX
            LOOP DELAY_MIDDLE
        POP CX
        LOOP DELAY_OUTER
    
    LOAD_STATE
    RET
DELAY_ONE_SECOND ENDP

SET_TIME PROC
    SAVE_STATE
    
    ; Clear screen and show set time interface
    CLEAR_SCREEN
    PRINT_LINE header1
    NEW_LINE
    NEW_LINE
    
    ; Set hours
    PRINT_LINE set_h
    INPUT_TWO hour
    
    ; Validate hours
    CMP hour, 23
    JLE VALID_HOUR
    MOV hour, 0
    VALID_HOUR:
    
    NEW_LINE
    
    ; Set minutes
    PRINT_LINE set_m
    INPUT_TWO mins
    
    ; Validate minutes
    CMP mins, 59
    JLE VALID_MINS
    MOV mins, 0
    VALID_MINS:
    
    NEW_LINE
    
    ; Set seconds
    PRINT_LINE set_s
    INPUT_TWO secs
    
    ; Validate seconds
    CMP secs, 59
    JLE VALID_SECS
    MOV secs, 0
    VALID_SECS:
    
    NEW_LINE
    NEW_LINE
    PRINT_LINE time_set_msg
    INPUT_ONE
    
    ; Clear screen for return to real time display
    CLEAR_SCREEN
    PRINT_LINE header1
    NEW_LINE
    PRINT_LINE toggle_msg
    NEW_LINE
    PRINT_LINE set_msg
    NEW_LINE
    PRINT_LINE choice0
    NEW_LINE
    NEW_LINE
    
    LOAD_STATE
    RET
SET_TIME ENDP

; =============ALARM SYSTEM PROCEDURES=============

ALARM_SYSTEM PROC
    CLEAR_SCREEN
    PRINT_LINE alarm_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE alarm_menu1
    NEW_LINE
    PRINT_LINE alarm_menu2
    NEW_LINE
    PRINT_LINE alarm_menu0
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE prompt
    INPUT_ONE
    NEW_LINE
    
    CMP AL, '0'
    JE  ALARM_BACK_TO_MAIN
    
    CMP AL, '1'
    JE  ALARM_SET
    
    CMP AL, '2'
    JE  ALARM_VIEW
    
    JMP ALARM_SYSTEM

ALARM_BACK_TO_MAIN:
    CLEAR_SCREEN
    JMP MAIN_MENU

ALARM_SET:
    CALL SET_ALARM
    CLEAR_SCREEN
    JMP ALARM_SYSTEM

ALARM_VIEW:
    CALL VIEW_ALARMS
    CLEAR_SCREEN
    JMP ALARM_SYSTEM

ALARM_SYSTEM ENDP

SET_ALARM PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE alarm_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE alarm_set_msg
    INPUT_ONE
    SUB AL, '1'        ; Convert to 0-based index
    CMP AL, 3
    JGE SET_ALARM_INVALID
    MOV current_alarm, AL
    
    NEW_LINE
    PRINT_LINE alarm_h_msg
    MOV BX, OFFSET alarm_hour
    MOV AH, 0
    ADD BX, AX
    PUSH BX
    PUSH AX
    
    ; Input first digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    MOV BL, 10
    MUL BL
    MOV CL, AL
    
    ; Input second digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    ADD CL, AL
    
    POP AX
    POP BX
    MOV [BX], CL
    
    ; Validate hour
    CMP [BX], 23
    JLE SET_ALARM_HOUR_OK
    MOV [BX], 0
SET_ALARM_HOUR_OK:
    
    NEW_LINE
    PRINT_LINE alarm_m_msg
    MOV BX, OFFSET alarm_minute
    MOV AH, 0
    ADD BX, AX
    PUSH BX
    PUSH AX
    
    ; Input first digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    MOV BL, 10
    MUL BL
    MOV CL, AL
    
    ; Input second digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    ADD CL, AL
    
    POP AX
    POP BX
    MOV [BX], CL
    
    ; Validate minute
    CMP [BX], 59
    JLE SET_ALARM_MIN_OK
    MOV [BX], 0
SET_ALARM_MIN_OK:
    
    NEW_LINE
    PRINT_LINE alarm_s_msg
    MOV BX, OFFSET alarm_second
    MOV AH, 0
    ADD BX, AX
    PUSH BX
    PUSH AX
    
    ; Input first digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    MOV BL, 10
    MUL BL
    MOV CL, AL
    
    ; Input second digit
    MOV AH, 1
    INT 21h
    SUB AL, 30h
    ADD CL, AL
    
    POP AX
    POP BX
    MOV [BX], CL
    
    ; Validate second
    CMP [BX], 59
    JLE SET_ALARM_SEC_OK
    MOV [BX], 0
SET_ALARM_SEC_OK:
    
    ; Set alarm as active
    MOV BX, OFFSET alarm_active
    MOV AH, 0
    ADD BX, AX
    MOV [BX], 1
    
    NEW_LINE
    PRINT_LINE alarm_success
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
SET_ALARM_INVALID:
    LOAD_STATE
    RET
SET_ALARM ENDP

VIEW_ALARMS PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE alarm_header
    NEW_LINE
    NEW_LINE
    
    MOV CX, 0          ; Counter for alarms
    MOV BX, 0          ; Index for alarm arrays
    
VIEW_ALARM_LOOP:
    CMP CX, 3
    JE  VIEW_ALARMS_END
    
    CMP alarm_active[BX], 1
    JNE VIEW_ALARM_NEXT
    
    ; Display alarm number
    MOV DL, CL
    ADD DL, '1'
    MOV AH, 2
    INT 21h
    MOV DL, ')'
    MOV AH, 2
    INT 21h
    MOV DL, ' '
    MOV AH, 2
    INT 21h
    
    ; Display alarm time
    PRINT_NUM alarm_hour[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM alarm_minute[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM alarm_second[BX]
    
    NEW_LINE
    
VIEW_ALARM_NEXT:
    INC CX
    INC BX
    JMP VIEW_ALARM_LOOP
    
VIEW_ALARMS_END:
    CMP CX, 0
    JNE VIEW_ALARMS_HAS_ALARMS
    PRINT_LINE alarm_no_alarms
    
VIEW_ALARMS_HAS_ALARMS:
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
    LOAD_STATE
    RET
VIEW_ALARMS ENDP

CHECK_ALARMS PROC
    SAVE_STATE
    
    MOV CX, 0          ; Counter for alarms
    MOV BX, 0          ; Index for alarm arrays
    
CHECK_ALARM_LOOP:
    CMP CX, 3
    JE  CHECK_ALARMS_END
    
    CMP alarm_active[BX], 1
    JNE CHECK_ALARM_NEXT
    
    ; Check if current time matches alarm time
    MOV AL, hour
    CMP AL, alarm_hour[BX]
    JNE CHECK_ALARM_NEXT
    
    MOV AL, mins
    CMP AL, alarm_minute[BX]
    JNE CHECK_ALARM_NEXT
    
    MOV AL, secs
    CMP AL, alarm_second[BX]
    JNE CHECK_ALARM_NEXT
    
    ; Alarm triggered!
    CALL DISPLAY_ALARM_TRIGGERED
    
CHECK_ALARM_NEXT:
    INC CX
    INC BX
    JMP CHECK_ALARM_LOOP
    
CHECK_ALARMS_END:
    LOAD_STATE
    RET
CHECK_ALARMS ENDP

DISPLAY_ALARM_TRIGGERED PROC
    SAVE_STATE
    
    ; Clear a line and display alarm message prominently
    SET_CURSOR 10, 0
    MOV CX, 80
    CLEAR_LINE:
        MOV DL, ' '
        MOV AH, 2
        INT 21h
        LOOP CLEAR_LINE
    
    SET_CURSOR 10, 20
    PRINT_LINE alarm_triggered
    
    ; Display the actual trigger time
    PRINT_CHAR ' '
    PRINT_CHAR 'a'
    PRINT_CHAR 't'
    PRINT_CHAR ' '
    
    ; Display current time
    PRINT_NUM hour
    PRINT_CHAR colon
    PRINT_NUM mins
    PRINT_CHAR colon
    PRINT_NUM secs
    
    LOAD_STATE
    RET
DISPLAY_ALARM_TRIGGERED ENDP

; =============TIMER PROCEDURES=====================

TIMER PROC
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE timer_menu1
    NEW_LINE
    PRINT_LINE timer_menu2
    NEW_LINE
    PRINT_LINE timer_menu0
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE prompt
    INPUT_ONE
    NEW_LINE
    
    CMP AL, '0'
    JE  TIMER_BACK_TO_MAIN
    
    CMP AL, '1'
    JE  TIMER_SET
    
    CMP AL, '2'
    JE  TIMER_START
    
    CMP AL, '3'
    JE  TIMER_RESET
    
    JMP TIMER

TIMER_BACK_TO_MAIN:
    CLEAR_SCREEN
    JMP MAIN_MENU

TIMER_SET:
    CALL SET_TIMER
    JMP TIMER

TIMER_START:
    CMP timer_hour, 0
    JNE TIMER_CAN_START
    CMP timer_minute, 0
    JNE TIMER_CAN_START
    CMP timer_second, 0
    JNE TIMER_CAN_START
    ; Timer is 00:00:00, can't start
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    PRINT_LINE timer_not_set_msg
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    JMP TIMER

TIMER_CAN_START:
    CALL START_TIMER
    JMP TIMER

TIMER_RESET:
    MOV timer_hour, 0
    MOV timer_minute, 0
    MOV timer_second, 0
    MOV timer_running, 0
    MOV timer_finished, 0
    MOV timer_paused, 0
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    PRINT_LINE timer_reset_msg
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    JMP TIMER

TIMER ENDP

SET_TIMER PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE timer_set_msg
    NEW_LINE
    NEW_LINE
    
    ; Set hours
    PRINT_LINE timer_h_msg
    INPUT_TWO timer_hour
    
    ; Validate hours
    CMP timer_hour, 23
    JLE TIMER_VALID_HOUR
    MOV timer_hour, 23
TIMER_VALID_HOUR:
    
    NEW_LINE
    
    ; Set minutes
    PRINT_LINE timer_m_msg
    INPUT_TWO timer_minute
    
    ; Validate minutes
    CMP timer_minute, 59
    JLE TIMER_VALID_MIN
    MOV timer_minute, 59
TIMER_VALID_MIN:
    
    NEW_LINE
    
    ; Set seconds
    PRINT_LINE timer_s_msg
    INPUT_TWO timer_second
    
    ; Validate seconds
    CMP timer_second, 59
    JLE TIMER_VALID_SEC
    MOV timer_second, 59
TIMER_VALID_SEC:
    
    NEW_LINE
    NEW_LINE
    PRINT_LINE timer_success_msg
    NEW_LINE
    PRINT_LINE timer_duration_msg
    PRINT_NUM timer_hour
    PRINT_CHAR ':'
    PRINT_NUM timer_minute
    PRINT_CHAR ':'
    PRINT_NUM timer_second
    NEW_LINE
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
    LOAD_STATE
    RET
SET_TIMER ENDP

START_TIMER PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE timer_start_msg
    NEW_LINE
    NEW_LINE
    
    ; Initialize timer state
    MOV timer_running, 1
    MOV timer_finished, 0
    MOV timer_paused, 0
    
    ; Initialize tick timing
    CALL GET_TICKS
    MOV AX, curr_tick
    MOV prev_tick, AX
    MOV tick_accum, 0
    
    ; Display initial timer
    SET_CURSOR 8, 30
    CALL DISPLAY_TIMER

TIMER_LOOP:
    ; --- Keyboard poll (non-blocking) ---
    MOV AH, 1
    INT 16h
    JZ  TIMER_CHECK_TIME    ; no key, move to timing
    ; key available
    MOV AH, 0
    INT 16h

    ;check key
    CMP AL, 'P'
    JE  TIMER_tOGGLE_PAUSE
    CMP AL, 'p'
    JE  TIMER_TOGGLE_PAUSE
    CMP AL, 'C'
    JE  TIMER_CANCEL
    CMP AL, 'c'
    JE  TIMER_CANCEL
    JMP TIMER_CHECK_TIME

TIMER_TOGGLE_PAUSE:
    MOV AL, timer_paused
    XOR AL, 1
    MOV timer_paused, AL

    ;update display
    SET_CURSOR 6, 0
    CMP timer_paused, 1
    JE TIMER_SHOW_PAUSED
    JMP TIMER_CHECK_TIME

TIMER_SHOW_PAUSED:
    SET_CURSOR 10, 20
    PRINT_LINE timer_pause_msg
    JMP TIMER_CHECK_TIME

TIMER_CANCEL:
    MOV timer_hour, 0
    MOV timer_minute, 0
    MOV timer_second, 0
    MOV timer_running, 0
    MOV timer_paused, 0
    MOV timer_finished, 0
    CLEAR_SCREEN
    PRINT_LINE timer_header
    NEW_LINE
    NEW_LINE
    PRINT_LINE timer_cancel_msg
    NEW_LINE
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    JMP TIMER_STOPPED

TIMER_CHECK_TIME:
    CMP timer_paused, 1
    JE TIMER_LOOP

    ; --- Timing based on BIOS tick counter ---
    CALL GET_TICKS
    MOV AX, curr_tick
    CMP AX, prev_tick
    JE  TIMER_LOOP          ; no new tick yet
    ; one (or more) ticks passed
    MOV prev_tick, AX
    ; accumulate ticks (~18 per second)
    MOV AL, tick_accum
    INC AL
    MOV tick_accum, AL
    MOV BL, ticks_per_second
    CMP AL, BL
    JB  TIMER_LOOP          ; not a full second yet
    ; one second elapsed
    MOV tick_accum, 0
    CALL DECREMENT_TIMER
    SET_CURSOR 8, 30
    CALL DISPLAY_TIMER
    
    ; Check if timer finished
    CMP timer_finished, 1
    JE  TIMER_FINISH
    
    JMP TIMER_LOOP

TIMER_FINISH:
    MOV timer_running, 0
    MOV timer_paused, 0
    SET_CURSOR 10, 20
    PRINT_LINE timer_finish_msg
    NEW_LINE
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    JMP TIMER_STOPPED


TIMER_STOPPED:
    LOAD_STATE
    RET
START_TIMER ENDP

DISPLAY_TIMER PROC
    SAVE_STATE
    
    ; Display timer hours
    PRINT_NUM timer_hour
    
    ; Display colon
    PRINT_CHAR ':'
    
    ; Display timer minutes
    PRINT_NUM timer_minute
    
    ; Display colon  
    PRINT_CHAR ':'
    
    ; Display timer seconds
    PRINT_NUM timer_second
    
    LOAD_STATE
    RET
DISPLAY_TIMER ENDP

DECREMENT_TIMER PROC
    SAVE_STATE
    
    ; Decrement seconds first
    MOV AL, timer_second
    CMP AL, 0
    JNE TIMER_DEC_SEC
    ; seconds is 0, need to borrow
    
    ; Check if timer is completely done
    MOV AL, timer_hour
    CMP AL, 0
    JNE TIMER_BORROW_FROM_HOUR
    MOV AL, timer_minute
    CMP AL, 0
    JNE TIMER_BORROW_FROM_MIN
    ; Timer is 00:00:00, it's finished
    MOV timer_finished, 1
    JMP DECREMENT_TIMER_END
    
TIMER_BORROW_FROM_HOUR:
    ; Borrow from hour
    DEC timer_hour
    MOV timer_minute, 59
    MOV timer_second, 59
    JMP DECREMENT_TIMER_END
    
TIMER_BORROW_FROM_MIN:
    ; Borrow from minute
    DEC timer_minute
    MOV timer_second, 59
    JMP DECREMENT_TIMER_END
    
TIMER_DEC_SEC:
    DEC timer_second
    
DECREMENT_TIMER_END:
    LOAD_STATE
    RET
DECREMENT_TIMER ENDP

; =============STOPWATCH PROCEDURES=====================

STOPWATCH PROC
    CLEAR_SCREEN
    PRINT_LINE stopwatch_header
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE stopwatch_menu1
    NEW_LINE
    ; PRINT_LINE stopwatch_menu2
    ; NEW_LINE
    PRINT_LINE stopwatch_menu3
    NEW_LINE
    ; PRINT_LINE stopwatch_menu4
    ; NEW_LINE
    PRINT_LINE stopwatch_menu5
    NEW_LINE
    PRINT_LINE stopwatch_menu0
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE prompt
    INPUT_ONE
    NEW_LINE
    
    CMP AL, '0'
    JE  STOPWATCH_BACK_TO_MAIN
    
    CMP AL, '1'
    JE  STOPWATCH_START
    
    CMP AL, '2'
    JE  STOPWATCH_PAUSE
    
    CMP AL, '3'
    JE  STOPWATCH_RESET
    
    CMP AL, '4'
    JE  STOPWATCH_LAP
    
    CMP AL, '5'
    JE  STOPWATCH_VIEW_LAPS
    
    JMP STOPWATCH

STOPWATCH_BACK_TO_MAIN:
    CLEAR_SCREEN
    JMP MAIN_MENU

STOPWATCH_START:
    CALL START_STOPWATCH
    JMP STOPWATCH

STOPWATCH_PAUSE:
    CALL PAUSE_STOPWATCH
    JMP STOPWATCH

STOPWATCH_RESET:
    CALL RESET_STOPWATCH
    JMP STOPWATCH

STOPWATCH_LAP:
    CALL RECORD_LAP
    JMP STOPWATCH

STOPWATCH_VIEW_LAPS:
    CALL VIEW_LAPS
    JMP STOPWATCH

STOPWATCH ENDP

START_STOPWATCH PROC
    SAVE_STATE
    
    ; Initialize stopwatch state
    MOV stopwatch_running, 1
    MOV stopwatch_paused, 0
    
    ; Initialize tick timing
    CALL GET_TICKS
    MOV AX, curr_tick
    MOV prev_tick, AX
    MOV tick_accum, 0
    
    ; Show running stopwatch interface
    CALL SHOW_RUNNING_STOPWATCH

STOPWATCH_LOOP:
    ; --- Keyboard poll (non-blocking) ---
    MOV AH, 1
    INT 16h
    JZ  STOPWATCH_CHECK_TIME    ; no key, move to timing
    ; key available
    MOV AH, 0
    INT 16h

    ; Check menu options
    CMP AL, '1'
    JE  STOPWATCH_TOGGLE_PAUSE
    CMP AL, '2'
    JE  STOPWATCH_RECORD_LAP
    CMP AL, '3'
    JE  STOPWATCH_RESET_LAPS
    CMP AL, '4'
    JE  STOPWATCH_RESET_FROM_RUNNING
    CMP AL, '5'
    JE  STOPWATCH_VIEW_LAPS_FROM_RUNNING
    CMP AL, '0'
    JE  STOPWATCH_STOP
    JMP STOPWATCH_CHECK_TIME

STOPWATCH_TOGGLE_PAUSE:
    MOV AL, stopwatch_paused
    XOR AL, 1
    MOV stopwatch_paused, AL
    ; Don't refresh screen, just toggle pause state
    JMP STOPWATCH_CHECK_TIME

STOPWATCH_RECORD_LAP:
    CALL RECORD_LAP_FROM_RUNNING
    JMP STOPWATCH_CHECK_TIME

STOPWATCH_RESET_LAPS:
    CALL RESET_LAP_TIMES
    JMP STOPWATCH_CHECK_TIME

STOPWATCH_RESET_FROM_RUNNING:
    CALL RESET_STOPWATCH
    JMP STOPWATCH_STOPPED

STOPWATCH_VIEW_LAPS_FROM_RUNNING:
    CALL VIEW_LAPS_FROM_RUNNING
    JMP STOPWATCH_CHECK_TIME

STOPWATCH_STOP:
    MOV stopwatch_running, 0
    JMP STOPWATCH_STOPPED

STOPWATCH_CHECK_TIME:
    CMP stopwatch_paused, 1
    JE STOPWATCH_LOOP

    ; --- Timing based on BIOS tick counter ---
    CALL GET_TICKS
    MOV AX, curr_tick
    CMP AX, prev_tick
    JE  STOPWATCH_LOOP          ; no new tick yet
    ; one (or more) ticks passed
    MOV prev_tick, AX
    ; accumulate ticks (~18 per second)
    MOV AL, tick_accum
    INC AL
    MOV tick_accum, AL
    MOV BL, ticks_per_second
    CMP AL, BL
    JB  STOPWATCH_LOOP          ; not a full second yet
    ; one second elapsed
    MOV tick_accum, 0
    CALL INCREMENT_STOPWATCH
    SET_CURSOR 8, 30
    CALL DISPLAY_STOPWATCH
    
    JMP STOPWATCH_LOOP

STOPWATCH_STOPPED:
    LOAD_STATE
    RET
START_STOPWATCH ENDP

SHOW_RUNNING_STOPWATCH PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE stopwatch_header
    NEW_LINE
    NEW_LINE
    
    ; Show appropriate message based on state
    CMP stopwatch_paused, 1
    JE  SHOW_PAUSED_MSG
    PRINT_LINE stopwatch_running_msg
    JMP SHOW_MENU
    
SHOW_PAUSED_MSG:
    PRINT_LINE stopwatch_pause_msg
    
SHOW_MENU:
    NEW_LINE
    NEW_LINE
    
    ; Show menu options
    PRINT_LINE stopwatch_running_menu1
    NEW_LINE
    PRINT_LINE stopwatch_running_menu2
    NEW_LINE
    PRINT_LINE stopwatch_running_menu3
    NEW_LINE
    PRINT_LINE stopwatch_running_menu4
    NEW_LINE
    PRINT_LINE stopwatch_running_menu5
    NEW_LINE
    PRINT_LINE stopwatch_running_menu0
    NEW_LINE
    NEW_LINE
    
    PRINT_LINE prompt
    
    LOAD_STATE
    RET
SHOW_RUNNING_STOPWATCH ENDP

RECORD_LAP_FROM_RUNNING PROC
    SAVE_STATE
    
    ; Check if we can record more laps
    CMP stopwatch_lap_count, 2
    JGE RECORD_LAP_FROM_RUNNING_FULL
    
    ; Record current stopwatch time as lap
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_hour
    ADD BX, AX
    MOV AL, stopwatch_hour
    MOV [BX], AL
    
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_minute
    ADD BX, AX
    MOV AL, stopwatch_minute
    MOV [BX], AL
    
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_second
    ADD BX, AX
    MOV AL, stopwatch_second
    MOV [BX], AL
    
    ; Increment lap count
    INC stopwatch_lap_count
    
    ; Show numbered lap confirmation message
    MOV AL, stopwatch_lap_count
    CMP AL, 1
    JE  SHOW_LAP1_MSG
    CMP AL, 2
    JE  SHOW_LAP2_MSG
    JMP RECORD_LAP_FROM_RUNNING_END

SHOW_LAP1_MSG:
    SET_CURSOR 12, 20
    PRINT_LINE stopwatch_lap1_msg
    JMP RECORD_LAP_FROM_RUNNING_END

SHOW_LAP2_MSG:
    SET_CURSOR 13, 20
    PRINT_LINE stopwatch_lap2_msg
    JMP RECORD_LAP_FROM_RUNNING_END

RECORD_LAP_FROM_RUNNING_FULL:
    ; Show maximum laps message
    SET_CURSOR 14, 20
    PRINT_LINE stopwatch_max_laps_msg
    JMP RECORD_LAP_FROM_RUNNING_END

RECORD_LAP_FROM_RUNNING_END:
    LOAD_STATE
    RET
RECORD_LAP_FROM_RUNNING ENDP

RESET_LAP_TIMES PROC
    SAVE_STATE
    
    ; Clear lap count
    MOV stopwatch_lap_count, 0
    
    ; Clear lap time arrays
    MOV lap_hour[0], 0
    MOV lap_hour[1], 0
    MOV lap_minute[0], 0
    MOV lap_minute[1], 0
    MOV lap_second[0], 0
    MOV lap_second[1], 0
    
    ; Clear any existing lap messages on screen
    SET_CURSOR 12, 20
    MOV CX, 30
    CLEAR_LAP1_MSG:
        MOV DL, ' '
        MOV AH, 2
        INT 21h
        LOOP CLEAR_LAP1_MSG
    
    SET_CURSOR 13, 20
    MOV CX, 30
    CLEAR_LAP2_MSG:
        MOV DL, ' '
        MOV AH, 2
        INT 21h
        LOOP CLEAR_LAP2_MSG
    
    SET_CURSOR 14, 20
    MOV CX, 30
    CLEAR_MAX_MSG:
        MOV DL, ' '
        MOV AH, 2
        INT 21h
        LOOP CLEAR_MAX_MSG
    
    ; Show confirmation message
    SET_CURSOR 15, 20
    PRINT_LINE stopwatch_lap_reset_msg
    
    LOAD_STATE
    RET
RESET_LAP_TIMES ENDP

VIEW_LAPS_FROM_RUNNING PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE stopwatch_header
    NEW_LINE
    NEW_LINE
    
    CMP stopwatch_lap_count, 0
    JE  VIEW_LAPS_FROM_RUNNING_NONE
    
    PRINT_LINE stopwatch_lap_header
    NEW_LINE
    
    MOV CL, 0          ; Counter for laps
    MOV BX, 0          ; Index for lap arrays
    
VIEW_LAP_FROM_RUNNING_LOOP:
    CMP CL, stopwatch_lap_count
    JE  VIEW_LAPS_FROM_RUNNING_END
    
    ; Display lap number
    MOV DL, CL
    ADD DL, '1'
    MOV AH, 2
    INT 21h
    MOV DL, ')'
    MOV AH, 2
    INT 21h
    MOV DL, ' '
    MOV AH, 2
    INT 21h
    
    ; Display lap time
    PRINT_NUM lap_hour[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM lap_minute[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM lap_second[BX]
    
    NEW_LINE
    
    INC CL
    INC BX
    JMP VIEW_LAP_FROM_RUNNING_LOOP
    
VIEW_LAPS_FROM_RUNNING_NONE:
    PRINT_LINE stopwatch_no_laps_msg
    
VIEW_LAPS_FROM_RUNNING_END:
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
    ; Return to running stopwatch interface
    CALL SHOW_RUNNING_STOPWATCH
    
    LOAD_STATE
    RET
VIEW_LAPS_FROM_RUNNING ENDP

PAUSE_STOPWATCH PROC
    SAVE_STATE
    
    ; Just toggle pause state without refreshing screen
    MOV AL, stopwatch_paused
    XOR AL, 1
    MOV stopwatch_paused, AL
    
    ; Wait for key press
    PRINT_LINE press_any_key
    INPUT_ONE
    
    LOAD_STATE
    RET
PAUSE_STOPWATCH ENDP

RESET_STOPWATCH PROC
    SAVE_STATE
    
    ; Reset all stopwatch data
    MOV stopwatch_hour, 0
    MOV stopwatch_minute, 0
    MOV stopwatch_second, 0
    MOV stopwatch_running, 0
    MOV stopwatch_paused, 0
    MOV stopwatch_lap_count, 0
    
    ; Clear lap times
    MOV lap_hour[0], 0
    MOV lap_hour[1], 0
    MOV lap_minute[0], 0
    MOV lap_minute[1], 0
    MOV lap_second[0], 0
    MOV lap_second[1], 0
    
    CLEAR_SCREEN
    PRINT_LINE stopwatch_header
    NEW_LINE
    NEW_LINE
    PRINT_LINE stopwatch_reset_msg
    NEW_LINE
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
    LOAD_STATE
    RET
RESET_STOPWATCH ENDP

RECORD_LAP PROC
    SAVE_STATE
    
    ; Check if we can record more laps
    CMP stopwatch_lap_count, 2
    JGE RECORD_LAP_FULL
    
    ; Record current stopwatch time as lap
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_hour
    ADD BX, AX
    MOV AL, stopwatch_hour
    MOV [BX], AL
    
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_minute
    ADD BX, AX
    MOV AL, stopwatch_minute
    MOV [BX], AL
    
    MOV AL, stopwatch_lap_count
    MOV AH, 0
    MOV BX, OFFSET lap_second
    ADD BX, AX
    MOV AL, stopwatch_second
    MOV [BX], AL
    
    ; Increment lap count
    INC stopwatch_lap_count
    
    ; Show confirmation
    SET_CURSOR 10, 20
    PRINT_LINE stopwatch_lap_msg
    
    JMP RECORD_LAP_END

RECORD_LAP_FULL:
    SET_CURSOR 10, 20
    PRINT_LINE stopwatch_max_laps_msg

RECORD_LAP_END:
    LOAD_STATE
    RET
RECORD_LAP ENDP

VIEW_LAPS PROC
    SAVE_STATE
    
    CLEAR_SCREEN
    PRINT_LINE stopwatch_header
    NEW_LINE
    NEW_LINE
    
    CMP stopwatch_lap_count, 0
    JE  VIEW_LAPS_NONE
    
    PRINT_LINE stopwatch_lap_header
    NEW_LINE
    
    MOV CL, 0          ; Counter for laps
    MOV BX, 0          ; Index for lap arrays
    
VIEW_LAP_LOOP:
    CMP CL, stopwatch_lap_count
    JE  VIEW_LAPS_END
    
    ; Display lap number
    MOV DL, CL
    ADD DL, '1'
    MOV AH, 2
    INT 21h
    MOV DL, ')'
    MOV AH, 2
    INT 21h
    MOV DL, ' '
    MOV AH, 2
    INT 21h
    
    ; Display lap time
    PRINT_NUM lap_hour[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM lap_minute[BX]
    MOV DL, ':'
    MOV AH, 2
    INT 21h
    PRINT_NUM lap_second[BX]
    
    NEW_LINE
    
    INC CL
    INC BX
    JMP VIEW_LAP_LOOP
    
VIEW_LAPS_NONE:
    PRINT_LINE stopwatch_no_laps_msg
    
VIEW_LAPS_END:
    NEW_LINE
    PRINT_LINE press_any_key
    INPUT_ONE
    
    LOAD_STATE
    RET
VIEW_LAPS ENDP

DISPLAY_STOPWATCH PROC
    SAVE_STATE
    
    ; Display stopwatch hours
    PRINT_NUM stopwatch_hour
    
    ; Display colon
    PRINT_CHAR ':'
    
    ; Display stopwatch minutes
    PRINT_NUM stopwatch_minute
    
    ; Display colon  
    PRINT_CHAR ':'
    
    ; Display stopwatch seconds
    PRINT_NUM stopwatch_second
    
    LOAD_STATE
    RET
DISPLAY_STOPWATCH ENDP

INCREMENT_STOPWATCH PROC
    SAVE_STATE
    
    ; Increment seconds first
    MOV AL, stopwatch_second
    INC AL
    MOV stopwatch_second, AL
    
    ; Check if seconds overflow (>= 60)
    CMP AL, 60
    JL  INCREMENT_STOPWATCH_END
    
    ; Reset seconds to 0 and increment minutes
    MOV stopwatch_second, 0
    MOV AL, stopwatch_minute
    INC AL
    MOV stopwatch_minute, AL
    
    ; Check if minutes overflow (>= 60)
    CMP AL, 60
    JL  INCREMENT_STOPWATCH_END
    
    ; Reset minutes to 0 and increment hours
    MOV stopwatch_minute, 0
    MOV AL, stopwatch_hour
    INC AL
    MOV stopwatch_hour, AL
    
    ; Check if hours overflow (>= 24)
    CMP AL, 24
    JL  INCREMENT_STOPWATCH_END
    
    ; Reset hours to 0 (stopwatch can go beyond 24 hours)
    MOV stopwatch_hour, 0
    
    INCREMENT_STOPWATCH_END:
    LOAD_STATE
    RET
INCREMENT_STOPWATCH ENDP


    END MAIN
    

