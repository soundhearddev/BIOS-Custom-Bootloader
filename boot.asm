; https://wiki.osdev.org/BIOS
; https://docs.oracle.com/cd/E19253-01/817-5477/817-5477.pdf
; 


[org 0x7C00]    ; Laufzeit ab Adresse 0x7C00
[bits 16] ; 16 Bit mode

; =========================
; Konfiguration
; =========================
CHAR_DELAY     equ 75      ; ms zwischen Buchstaben
WORD_DELAY     equ 100     ; ms Pause für Leerzeichen
NEWLINE_DELAY  equ 400     ; ms Pause für Zeilenumbruch
TEXT_COLOR     equ 0x0F    ; Weiße Schrift (alt. 0x0A = Hellgrün, 0x0E = Gelb)

; =========================
; Start
; =========================
start:
    ; Segment-Register setzen
    xor ax, ax         ; setzt AX auf 0
    mov ds, ax       ; setzt DS auf 0
    mov es, ax       ; setzt ES auf 0
    
    ; Stack einrichten
    mov ss, ax              ; setzt SS auf 0
    mov sp, 0x7C00     ; setzt SP auf 0x7C00
    
    ; Bildschirm löschen (Modus 3: 80x25 Text)
    mov ax, 0x0003      ; setzt AX auf 0x0003
    ; lädt BIOS Videomodus
    ; läft den Text modus 80x25 Text, 16 Farben

    int 0x10 ; BIOS interrupt
    
    ; Cursor ausblenden
    mov ah, 0x01 ;BIOS funktion = Cursor setzen
    mov cx, 0x2000      ; Bit 13 gesetzt = unsichtbar
    int 0x10 ; Refresh
    
    ; Teletype-Modus vorbereiten
    mov ah, 0x0E ; BIOS funktion = TTY ausgabe
    mov bl, TEXT_COLOR
    xor bh, bh          ; Seite 0
    
    ; Erste Pause vor dem ersten
    xor cx, cx
    mov dx, 1500        ; 1.5 Sekunden warten
    call wait_ms
    
    ; Erste Nachricht ausgeben
    mov si, msg_start

.print_first:
    lodsb                  ; AL = 'H', SI++
    test al, al             ; prüft AL = 0
    jz .first_done     ;jump zu .first_done
    int 0x10              ;AH = 0x0E
    jmp .print_first  ;wiederholen
    
.first_done:
    ; Lange Pause nach 
    xor cx, cx
    mov dx, 2000        ; 2 Sekunden warten
    call wait_ms
    
    ; Text
    mov si, text

; =========================
; Hauptschleife
; =========================
next_char:
    lodsb               ; AL = [SI], SI++
    
    test al, al         ; Null-Terminator?
    jz finish
    
    cmp al, 10          ; Zeilenumbruch?
    je handle_newline
    
    cmp al, ' '         ; Leerzeichen?
    je handle_space
    
    ; Normales Zeichen ausgeben
    int 0x10
    
    ; Kurzes Delay
    push dx
    push cx
    xor cx, cx
    mov dx, CHAR_DELAY
    call wait_ms
    pop cx
    pop dx
    
    jmp next_char

; =========================
; Leerzeichen
; =========================
handle_space:
    int 0x10            ; Leerzeichen ausgeben
    
    push dx
    push cx
    xor cx, cx
    mov dx, WORD_DELAY
    call wait_ms
    pop cx
    pop dx
    
    jmp next_char

; =========================
; Zeilenumbruch
; =========================
handle_newline:
    ; CR ausgeben
    mov al, 13
    int 0x10
    
    ; LF ausgeben
    mov al, 10
    int 0x10
    
    push dx
    push cx
    xor cx, cx
    mov dx, NEWLINE_DELAY
    call wait_ms
    pop cx
    pop dx
    
    jmp next_char

; =========================
; Programmende
; =========================
finish:
    int 0x10

.print_end:
    lodsb
    test al, al
    jz halt_system
    int 0x10
    jmp .print_end

halt_system:
    cli
    hlt
    jmp halt_system

; =========================
; Delay-Funktion
; INT 15h, AH=86h: Warten in Mikrosekunden
; CX:DX = Mikrosekunden
; Eingang: DX = Millisekunden
; =========================
wait_ms:
    push ax
    push bx
    
    ; Millisekunden * 1000 = Mikrosekunden
    ; DX * 1000 -> CX:DX
    mov ax, dx
    mov bx, 1000
    mul bx              ; DX:AX = AX * 1000
    
    mov cx, dx          ; Obere 16 Bit
    mov dx, ax          ; Untere 16 Bit
    
    mov ah, 0x86
    int 0x15            ; Warten
    
    pop bx
    pop ax
    ret

; =========================
; Text
; =========================
msg_start:
    db 'Hallo',0 ; oder halt irgentwas. ist wie eine art titel

text:
    ; die 10 sind immer die zeilenumbrüche
    db 10,10,' das hier ist ein Test',10
    db 'Hier kann Text angezeigt werden',10,10
    db 'und dann kommt das ende mit 0',0

; =========================
; Padding auf 512 Byte
; =========================
times 510-($-$$) db 0
dw 0xAA55