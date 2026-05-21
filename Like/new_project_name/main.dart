import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Importando as telas de Motorista e Passageiro
import 'screens/driver_screen.dart';
import 'screens/passenger_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    print("✅ Firebase foi inicializado com sucesso!");
  } catch (e) {
    print("❌ Erro ao inicializar o Firebase: $e");
  }
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Motoristas',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  String _tipoUsuario = 'Passageiro';
  final List<String> _tiposUsuario = ['Passageiro', 'Motorista'];
  bool _isLoading = false;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<void> _realizarLogin() async {
    setState(() {
      _isLoading = true;
    });

    String email = _emailController.text.trim();
    String senha = _senhaController.text.trim();

    if (email.isEmpty || senha.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Email e senha não podem estar vazios!')),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      UserCredential user = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      print("✅ Usuário logado: ${user.user?.email}");
      _redirecionarUsuario();
    } catch (e) {
      print("❌ Erro no login: $e");
      _exibirMensagemErro(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _cadastrarUsuario() async {
    setState(() {
      _isLoading = true;
    });

    String email = _emailController.text.trim();
    String senha = _senhaController.text.trim();

    if (email.isEmpty || senha.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Email e senha não podem estar vazios!')),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      UserCredential newUser = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );
      print("✅ Novo usuário cadastrado: ${newUser.user?.email}");
      _redirecionarUsuario();
    } catch (signupError) {
      print("❌ Erro ao cadastrar: $signupError");
      _exibirMensagemErro(signupError);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loginComGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login com Google cancelado.')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      print("✅ Usuário logado com Google: ${userCredential.user?.email}");
      _redirecionarUsuario();
    } catch (e) {
      print("❌ Erro no login com Google: $e");
      _exibirMensagemErro(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _redirecionarUsuario() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (_tipoUsuario == 'Motorista') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MotoristaScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PassengerScreen()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Usuário não autenticado.')),
      );
    }
  }

  void _exibirMensagemErro(dynamic erro) {
    String mensagemErro = "Erro desconhecido.";
    if (erro.toString().contains('wrong-password')) {
      mensagemErro = "Senha incorreta. Tente novamente.";
    } else if (erro.toString().contains('invalid-email')) {
      mensagemErro = "Email inválido. Use um email válido.";
    } else if (erro.toString().contains('weak-password')) {
      mensagemErro = "A senha deve ter pelo menos 6 caracteres.";
    } else if (erro.toString().contains('invalid-credential')) {
      mensagemErro = "Credenciais inválidas. Verifique email e senha.";
    } else if (erro.toString().contains('user-not-found')) {
      mensagemErro = "Usuário não encontrado.";
    } else if (erro.toString().contains('email-already-in-use')) {
      mensagemErro = "Este email já está em uso.";
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemErro)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login / Cadastro")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: _tipoUsuario,
              onChanged: (String? novoValor) {
                setState(() {
                  _tipoUsuario = novoValor!;
                });
              },
              items: _tiposUsuario.map<DropdownMenuItem<String>>((String valor) {
                return DropdownMenuItem<String>(
                  value: valor,
                  child: Text(valor),
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email", border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: InputDecoration(labelText: "Senha", border: OutlineInputBorder()),
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _realizarLogin,
              child: Text("Entrar"),
            ),
            SizedBox(height: 10),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _cadastrarUsuario,
              child: Text("Cadastrar"),
            ),
            SizedBox(height: 10),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _loginComGoogle,
              child: Text("Entrar com Google"),
            ),
          ],
        ),
      ),
    );
  }
}

class MotoristaScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tela do Motorista")),
      body: Center(
        child: Text('Bem-vindo, Motorista!', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}

class PassengerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tela do Passageiro")),
      body: Center(
        child: Text('Bem-vindo, Passageiro!', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}