Nutzung:

Dieses Programm aus gedacht für die nutzung in einer virtuellen Machine, aber es ist möglich das programm auf richtiger Hardware auszuführen.

# INSTALLATION AUF VIRTUELLER MASCHINE
## Win: <br>
Funktioniert in: Virtualbox, HyperV, Vmware, etc.

Hardware Specs: 

* RAM: 64 MB 
* Betriebssystem: 64 bit
* CPU: 1 Kern reicht völlig aus
* Speicher: Abhängig aber eigentlich null

## Linux<br>
genau das gleiche


# INSTALLATION AUF FESTBLATTE: 

### 1. isntalliern von nasm

## windows: <br>
keine ahnung irgendwie halt<br>
finde es selber herraus

## Linux:

```bash
apt install nasm

pacman -S nasm (pacman -Sy für datenbank update)
```

### 2. asm datei holen/erstellen

in .bin umwandeln

```bash
nasm -f bin boot.asm -o boot.bin
```

```bash
ls -l boot.bin
# size sollte 512 sein
```

```bash
lsblk
# Festblatte suchen (sda sdb nvme0 oder so)
```

### 3. schreiben auf festblatte

<br>
░██╗░░░░░░░██╗░█████╗░██████╗░███╗░░██╗██╗███╗░░██╗░██████╗░
░██║░░██╗░░██║██╔══██╗██╔══██╗████╗░██║██║████╗░██║██╔════╝░
░╚██╗████╗██╔╝███████║██████╔╝██╔██╗██║██║██╔██╗██║██║░░██╗░
░░████╔═████║░██╔══██║██╔══██╗██║╚████║██║██║╚████║██║░░╚██╗
░░╚██╔╝░╚██╔╝░██║░░██║██║░░██║██║░╚███║██║██║░╚███║╚██████╔╝
░░░╚═╝░░░╚═╝░░╚═╝░░╚═╝╚═╝░░╚═╝╚═╝░░╚══╝╚═╝╚═╝░░╚══╝░╚═════╝░

#### DIESER PROZESS WIRD DIE GESAMTE FESTBLATTE ÜBERSCHREIBEN UND LÖSCHEN <br> BITTE NUR MIT VIRTUELLER MASCHINE ARBEITEN

```bash
dd if=boot.bin of=/dev/sda bs=512 count=1
```

sicherstellen:

```bash
sync
```

neustarten und dann bootet das system in den bootloader
