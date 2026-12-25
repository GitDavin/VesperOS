CC = x86_64-w64-mingw32-gcc
NASM = nasm

CFLAGS = -ffreestanding -fno-stack-protector -fno-stack-check -fshort-wchar -mno-red-zone -maccumulate-outgoing-args
LDFLAGS = -nostdlib -znocombreloc -Ttext=0x0 -Wl,--subsystem,10 -e adx1_entry

all: vesperos.iso

adx1.o: src/adx1.asm
	$(NASM) -f win64 src/adx1.asm -o adx1.o

ngn_kernel.o: src/ngn_kernel.c
	$(CC) $(CFLAGS) -c src/ngn_kernel.c -o ngn_kernel.o

BOOTX64.EFI: adx1.o ngn_kernel.o
	$(CC) $(LDFLAGS) adx1.o ngn_kernel.o -o BOOTX64.EFI

vesperos.iso: BOOTX64.EFI
	dd if=/dev/zero of=fat.img bs=1k count=2880
	mformat -i fat.img -f 2880 ::
	mmd -i fat.img ::/EFI
	mmd -i fat.img ::/EFI/BOOT
	mcopy -i fat.img BOOTX64.EFI ::/EFI/BOOT
	mkdir -p iso
	cp fat.img iso/
	xorriso -as mkisofs -R -f -e fat.img -no-emul-boot -o vesperos.iso iso/

clean:
	rm -rf *.o *.EFI *.img *.iso iso/
