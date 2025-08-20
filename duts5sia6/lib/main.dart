import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ===== MODEL =====
class Menu {
  final String nama;
  final String gambar;
  final double harga;

  Menu({required this.nama, required this.gambar, required this.harga});
}

class Pesanan {
  final Menu menu;
  int jumlah;

  Pesanan({required this.menu, this.jumlah = 1});

  double get totalHarga => menu.harga * jumlah;
}

// ===== APP =====
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pemesanan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const SplashScreen(),
    );
  }
}

// ===== HALAMAN 1 : SPLASH SCREEN =====
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuView()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pinkAccent, Colors.orangeAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text("🍽️", style: TextStyle(fontSize: 80)),
              SizedBox(height: 20),
              Text(
                "Selamat Datang di\nAplikasi Pemesanan Makanan",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== HALAMAN 2 : MENU VIEW =====
class MenuView extends StatefulWidget {
  const MenuView({super.key});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  final List<Menu> daftarMenu = [
    Menu(
        nama: "Nasi Goreng",
        gambar: "assets/images/nasi_goreng.jpg",
        harga: 20000),
    Menu(
        nama: "Marugame",
        gambar: "assets/images/marugamen.jpg",
        harga: 80000),
    Menu(nama: "Mie Ramen", gambar: "assets/images/ramen.jpg", harga: 49000),
    Menu(nama: "Sushi", gambar: "assets/images/sushi.jpg", harga: 60000),
    Menu(nama: "Jus Naga", gambar: "assets/images/jus_naga.jpg", harga: 60000),
  ];

  final List<Pesanan> keranjang = [];

  void tambahPesanan(Menu menu) {
    setState(() {
      final index = keranjang.indexWhere((p) => p.menu.nama == menu.nama);
      if (index >= 0) {
        keranjang[index].jumlah++;
      } else {
        keranjang.add(Pesanan(menu: menu));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pinkAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text(
              "Menu Makanan",
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: daftarMenu.length,
                itemBuilder: (context, index) {
                  final menu = daftarMenu[index];
                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(menu.gambar,
                            width: 60, height: 60, fit: BoxFit.cover),
                      ),
                      title: Text(menu.nama,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Rp ${menu.harga.toStringAsFixed(0)}"),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.pink),
                        onPressed: () => tambahPesanan(menu),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.shopping_cart),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PesananView(keranjang: keranjang),
            ),
          );
        },
      ),
    );
  }
}

// ===== HALAMAN 3 : PESANAN VIEW =====
class PesananView extends StatefulWidget {
  final List<Pesanan> keranjang;

  const PesananView({super.key, required this.keranjang});

  @override
  State<PesananView> createState() => _PesananViewState();
}

class _PesananViewState extends State<PesananView> {
  void editJumlah(Pesanan p) {
    final controller = TextEditingController(text: p.jumlah.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Jumlah"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Jumlah"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              final newJumlah = int.tryParse(controller.text) ?? p.jumlah;
              setState(() {
                p.jumlah = newJumlah > 0 ? newJumlah : 1;
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalMenu = widget.keranjang.length;
    int totalPesanan =
        widget.keranjang.fold(0, (sum, p) => sum + p.jumlah);
    double totalHargaSemua =
        widget.keranjang.fold(0, (sum, p) => sum + p.totalHarga);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text("Pesanan Anda"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pinkAccent, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.keranjang.length,
                itemBuilder: (context, index) {
                  final p = widget.keranjang[index];
                  return Card(
                    color: Colors.white.withOpacity(0.9),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          p.menu.gambar,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(p.menu.nama,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Harga: Rp ${p.menu.harga.toStringAsFixed(0)}"),
                          Text("Jumlah: ${p.jumlah}"),
                          Text(
                              "Total Harga Menu: Rp ${p.totalHarga.toStringAsFixed(0)}"),
                        ],
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => editJumlah(p),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                if (p.jumlah > 1) {
                                  p.jumlah--;
                                } else {
                                  widget.keranjang.remove(p);
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.pink),
                            onPressed: () {
                              setState(() {
                                p.jumlah++;
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                widget.keranjang.remove(p);
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pinkAccent, Colors.blueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "Total Menu: $totalMenu\nTotal Pesanan: $totalPesanan\nTotal Harga Semua Pesanan: Rp ${totalHargaSemua.toStringAsFixed(0)}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
