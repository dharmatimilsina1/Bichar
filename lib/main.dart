import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    hide User;
import 'dart:convert';

// ==========================================
// खण्ड १: MAIN, APP THEME र AUTHENTICATION
// ==========================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await Supabase.initialize(
    url: 'https://uwgyrsbvtmbnmiuitsjo.supabase.co',
    anonKey: 'YOUR_ACTUAL_PUBLISHABLE_KEY',
    accessToken: () async {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    },
  );

  runApp(const BicharApp());
}

// ==========================================
// BICHAR APP
// ==========================================

class BicharApp extends StatelessWidget {
  const BicharApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bichar',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorSchemeSeed: const Color(0xFFE50914),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1.5,
            ),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ==========================================
// AUTH GATE
// ==========================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return const HomePage();
        }

        return const LoginPage();
      },
    );
  }
}

// ==========================================
// LOGIN PAGE
// ==========================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Email र Password लेख्नुहोस्');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login असफल भयो');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      showMessage('पहिले Email लेख्नुहोस्');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );
      showMessage('Password reset email पठाइयो');
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'समस्या भयो');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bichar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 35),

                Center(
                  child: Image.asset(
                    'assets/images/logo (1).jpg',
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Bichar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Your Voice, Your Opinion',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 40),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: loading ? null : resetPassword,
                    child: const Text('Forgot Password?'),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            height: 23,
                            width: 23,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Flexible(
                      child: Text("Don't have an account?"),
                    ),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignupPage(),
                                ),
                              );
                            },
                      child: const Text(
                        'Create New Account',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// SIGNUP PAGE
// ==========================================

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;

  Future<void> signup() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showMessage('सबै विवरण भर्नुहोस्');
      return;
    }

    if (password.length < 6) {
      showMessage('Password कम्तीमा ६ अक्षरको हुनुपर्छ');
      return;
    }

    setState(() => loading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseAuth.instance.currentUser?.getIdToken(true);

      final user = credential.user;

      if (user == null) {
        throw Exception('Account बनाउन सकिएन');
      }

      await user.updateDisplayName(name);

      await FirebaseFirestore.instance
          .collection('publicProfiles')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        showMessage('Account सफलतापूर्वक बन्यो');
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Signup असफल भयो');
    } on FirebaseException catch (e) {
      showMessage(e.message ?? 'Profile सुरक्षित गर्न सकिएन');
    } catch (e) {
      showMessage('केही समस्या भयो');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 25),

              const Icon(
                Icons.person_add_alt_1_rounded,
                size: 70,
                color: Colors.red,
              ),

              const SizedBox(height: 15),

              const Text(
                'Join Bichar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: loading ? null : signup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          height: 23,
                          width: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'CREATE ACCOUNT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// खण्ड १ समाप्त
// ==========================================

// ==========================================
// खण्ड २: HOME PAGE र GHAR COMPOSER
// HOME PAGE
// ==========================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Ghar',
    'Explores',
    'Top Debates',
    'Activity',
    'Identity',
  ];

  final TextEditingController composerController =
      TextEditingController();

  final FocusNode composerFocusNode = FocusNode();

  final ImagePicker picker = ImagePicker();

  bool composerVisible = false;
  bool isSubmitting = false;
  bool isOpinion = false;

  String? activeOpinionPostId;
  XFile? selectedImage;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void openComposer() {
    setState(() {
      composerVisible = true;
      isOpinion = false;
      activeOpinionPostId = null;
      selectedImage = null;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(composerFocusNode);
    });
  }

  void openOpinionComposer(String postId) {
    setState(() {
      composerVisible = true;
      isOpinion = true;
      activeOpinionPostId = postId;
      selectedImage = null;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(composerFocusNode);
    });
  }

  Future<void> pickImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      if (mounted) {
        showMessage('फोटो छान्न सकिएन');
      }
    }
  }

  Future<void> submitComposer() async {
    final text = composerController.text.trim();

    if (text.isEmpty) {
      showMessage('पहिले आफ्नो विचार लेख्नुहोस्');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      showMessage('पहिले Login गर्नुहोस्');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      if (isOpinion && activeOpinionPostId != null) {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(activeOpinionPostId)
            .collection('opinions')
            .add({
          'uid': user.uid,
          'name': user.displayName ?? 'User',
          'text': text,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          showMessage('Opinion प्रकाशित भयो');
        }
      } else {
          String? uploadedPhotoUrl;

if (selectedImage != null) {
  final extension =
      selectedImage!.name.split('.').last.toLowerCase();

  final contentType = extension == 'png'
      ? 'image/png'
      : extension == 'webp'
          ? 'image/webp'
          : 'image/jpeg';

  final filePath =
      '${user.uid}/${DateTime.now().millisecondsSinceEpoch}.$extension';

  await Supabase.instance.client.storage
      .from('post-photos')
      .upload(
        filePath,
        File(selectedImage!.path),
        fileOptions: FileOptions(
          contentType: contentType,
        ),
      );

  uploadedPhotoUrl = Supabase.instance.client.storage
      .from('post-photos')
      .getPublicUrl(filePath);
}
        await FirebaseFirestore.instance
            .collection('posts')
            .add({
          'uid': user.uid,
          'name': user.displayName ?? 'User',
          'text': text,
          'photoUrl': uploadedPhotoUrl,
          'createdAt': FieldValue.serverTimestamp(),
          'agreedBy': [],
        });

        if (mounted) {
          showMessage('तपाईंको विचार प्रकाशित भयो');
        }
      }

      if (mounted) {
        composerController.clear();

        setState(() {
          composerVisible = false;
          isSubmitting = false;
          isOpinion = false;
          activeOpinionPostId = null;
          selectedImage = null;
        });

        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });

        showMessage('प्रकाशित गर्न सकिएन: $e');
      }
    }
  }

  Future<void> toggleAgree(
    DocumentReference<Map<String, dynamic>> postRef,
    List<String> agreedBy,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      if (agreedBy.contains(user.uid)) {
        await postRef.update({
          'agreedBy': FieldValue.arrayRemove([user.uid]),
        });
      } else {
        await postRef.update({
          'agreedBy': FieldValue.arrayUnion([user.uid]),
        });
      }
    } catch (e) {
      if (mounted) {
        showMessage('Agree गर्न सकिएन');
      }
    }
  }

  Future<void> spreadPost(
  DocumentReference<Map<String, dynamic>> postRef,
  String text,
) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        title: 'Bichar - Spread this Voice',
      ),
    );

    await postRef.update({
      'spreadCount': FieldValue.increment(1),
    });
  } catch (e) {
    if (mounted) {
      showMessage('पोस्ट Share गर्न सकिएन');
    }
  }
  }

  Widget buildComposer() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isOpinion ? 'Write your Opinion' : 'Voice your thoughts',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: isSubmitting ? null : () {
                  setState(() {
                    composerVisible = false;
                    isOpinion = false;
                    activeOpinionPostId = null;
                    selectedImage = null;
                  });
                  composerController.clear();
                  FocusScope.of(context).unfocus();
                },
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          TextField(
            controller: composerController,
            focusNode: composerFocusNode,
            autofocus: true,
            minLines: 1,
            maxLines: isOpinion ? 3 : 4,
            maxLength: isOpinion ? 1500 : 2000,
            decoration: InputDecoration(
              hintText: isOpinion ? 'Write your opinion...' : 'What is on your mind?',
              counterText: '',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: const OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          if (!isOpinion) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: isSubmitting ? null : pickImage,
                icon: const Icon(Icons.photo_library_outlined, color: Colors.red, size: 18),
                label: const Text('Add Photo'),
                style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
            ),
            if (selectedImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(File(selectedImage!.path), height: 130, fit: BoxFit.cover),
              ),
              TextButton.icon(
                onPressed: isSubmitting ? null : () => setState(() => selectedImage = null),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove Photo'),
              ),
            ],
          ],
          const SizedBox(height: 4),
          SizedBox(
            height: 42,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : submitComposer,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: isSubmitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(isOpinion ? 'PUBLISH OPINION' : 'VOICE IT'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOpinionPostPreview() {
    final postId = activeOpinionPostId;
    if (postId == null) return const SizedBox.shrink();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('posts').doc(postId).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        if (data == null) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: Text('सम्बन्धित पोस्ट लोड हुँदैछ...'),
          );
        }
        final postText = data['text']?.toString() ?? '';
        final photoUrl = data['photoUrl']?.toString() ?? '';
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 2),
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.reply, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(data['name']?.toString() ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    if (postText.isNotEmpty)
                      Text(postText, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.25)),
                    if (photoUrl.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Image.network(photoUrl, height: 48, width: 64, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildGhar() {
    final user = FirebaseAuth.instance.currentUser;
    final isTypingOpinion = composerVisible && isOpinion;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 1),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/logo (1).jpg', width: 42, height: 42, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const CircleAvatar(radius: 21, child: Icon(Icons.forum)),
                ),
              ),
              const SizedBox(width: 9),
              const Text('Bichar', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
              const Spacer(),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Settings',
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
                    icon: const Icon(Icons.settings_outlined, size: 26),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SamvadPage())),
                    child: SizedBox(
                      width: 40, height: 40,
                      child: Stack(alignment: Alignment.center, children: [
                        Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE50914), width: 2))),
                        Positioned(right: 7, bottom: 9, child: Container(width: 19, height: 15, decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(10)), child: const Center(child: Icon(Icons.more_horiz, color: Colors.white, size: 13)))),
                        Positioned(left: 7, top: 9, child: Container(width: 21, height: 16, decoration: BoxDecoration(color: const Color(0xFFE50914), borderRadius: BorderRadius.circular(10)), child: const Center(child: Icon(Icons.more_horiz, color: Colors.white, size: 14)))),
                      ]),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isTypingOpinion) ...[
          buildOpinionPostPreview(),
          buildComposer(),
          const Spacer(),
        ] else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 7),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Welcome, ${user?.displayName ?? 'User'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: InkWell(
              onTap: openComposer,
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(13), border: Border.all(color: Colors.grey.shade300)),
                child: const Row(children: [Icon(Icons.edit, color: Colors.red, size: 22), SizedBox(width: 10), Expanded(child: Text('What is on your mind? Voice it...', style: TextStyle(color: Colors.grey, fontSize: 14))) ]),
              ),
            ),
          ),
          if (composerVisible) buildComposer(),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 5),
            child: Align(alignment: Alignment.centerLeft, child: Text('Voices', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection('posts').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (snapshot.hasError) return const Center(child: Text('पोस्ट लोड गर्न समस्या भयो।'));
                final posts = snapshot.data?.docs ?? [];
                if (posts.isEmpty) return const Center(child: Text('अहिलेसम्म कुनै Voice छैन।\nपहिलो विचार तपाईं राख्नुहोस्!', textAlign: TextAlign.center));
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return PostCard(
                      post: post,
                      onAgree: (agreedBy) => toggleAgree(post.reference, agreedBy),
                      onOpinion: () => openOpinionComposer(post.id),
                      onSpread: (text) => spreadPost(post.reference, text),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget buildSelectedPage() {
    switch (selectedIndex) {
      case 0:
        return buildGhar();

      case 1:
        return ExplorePage();

      case 2:
        return TopDebatesPage();

      case 3:
        return ActivityPage();

      case 4:
        return const IdentityPage();

      default:
        return buildGhar();
    }
  }

  @override
  void dispose() {
    composerController.dispose();
    composerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: selectedIndex == 0
          ? null
          : AppBar(
              title: Text(titles[selectedIndex]),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SettingsPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),

      body: buildSelectedPage(),

      bottomNavigationBar: MediaQuery.of(context).viewInsets.bottom > 0
          ? null
          : BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          FocusScope.of(context).unfocus();

          setState(() {
            selectedIndex = index;
            composerVisible = false;
            isOpinion = false;
            activeOpinionPostId = null;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ghar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Top Debate',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Identity',
          ),
        ],
      ),
    );
  }
}
