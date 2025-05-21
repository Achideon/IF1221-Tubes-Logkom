# Makefile untuk Tugas Besar Logika Komputasional

# Path direktori
SRC_DIR = src
DOC_DIR = doc

# File sumber
SRC_FILES = $(SRC_DIR)/main.pl $(SRC_DIR)/map.pl $(SRC_DIR)/facts.pl $(SRC_DIR)/inventory.pl

# Command untuk menjalankan program
run:
	@echo "Menjalankan game Prolog..."
	cd $(SRC_DIR) && gprolog --consult-file=main.pl

# Cek sintaks semua file .pl
check:
	@echo "Memeriksa semua file sumber Prolog..."
	swipl -q -t halt -s $(SRC_DIR)/main.pl

# Bersihkan file hasil eksekusi (jika ada file sementara dibuat)
clean:
	@echo "Tidak ada file sementara yang perlu dibersihkan."

# Buka dokumentasi
doc:
	open $(DOC_DIR)/Progress1_G04.pdf

# Bantuan
help:
	@echo "Perintah yang tersedia:"
	@echo "  make run     - Menjalankan program dari main.pl"
	@echo "  make check   - Mengecek sintaks file Prolog"
	@echo "  make clean   - Bersihkan file sementara (jika ada)"
	@echo "  make doc     - Membuka dokumentasi progress"
	@echo "  make help    - Menampilkan bantuan ini"
