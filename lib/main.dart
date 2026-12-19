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

  // =================================
  // NOTIFICATION FUNCTION
  // =================================

  Future<void> sendNotification({
    required String recipientUid,
    required String type,
    required String message,
    String? postId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null ||
        recipientUid.isEmpty ||
        recipientUid == user.uid) {
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(recipientUid)
          .collection('items')
          .add({
        'type': type,
        'fromUid': user.uid,
        'fromName': user.displayName ?? 'User',
        'message': message,
        'postId': postId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Notification error: $e');
    }
  }

  // =================================
  // HOMEPAGE VARIABLES
  // =================================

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
  final postRef = FirebaseFirestore.instance
      .collection('posts')
      .doc(activeOpinionPostId);

  final postSnapshot = await postRef.get();
  final postData = postSnapshot.data();

  await postRef.collection('opinions').add({
    'uid': user.uid,
    'name': user.displayName ?? 'User',
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
  });

  if (postData != null) {
    await sendNotification(
      recipientUid: postData['uid']?.toString() ?? '',
      type: 'opinion',
      message: '${user.displayName ?? 'कसैले'} तपाईंको Voice मा Opinion लेख्नुभयो।',
      postId: activeOpinionPostId!,
    );
  }

  if (mounted) {
    showMessage('Opinion प्रकाशित भयो');
  }
      }
        else {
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
    final isRemoving = agreedBy.contains(user.uid);

    if (isRemoving) {
      await postRef.update({
        'agreedBy': FieldValue.arrayRemove([user.uid]),
      });
    } else {
      await postRef.update({
        'agreedBy': FieldValue.arrayUnion([user.uid]),
      });

      final postSnapshot = await postRef.get();
      final postData = postSnapshot.data();

      if (postData != null) {
        final ownerUid = postData['uid']?.toString() ?? '';

        await sendNotification(
          recipientUid: ownerUid,
          type: 'agree',
          message: '${user.displayName ?? 'कसैले'} तपाईंको Voice मा Agree गर्नुभयो।',
          postId: postRef.id,
        );
      }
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
    stream: FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .snapshots(),
    builder: (context, snapshot) {
      final data = snapshot.data?.data();

      if (data == null) {
        return const Center(
          child: Text('सम्बन्धित पोस्ट लोड हुँदैछ...'),
        );
      }

      final postText = data['text']?.toString() ?? '';
      final photoUrl = data['photoUrl']?.toString() ?? '';

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.reply,
                  color: Colors.red,
                  size: 25,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    data['name']?.toString() ?? 'User',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (postText.isNotEmpty)
              Text(
                postText,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.5,
                ),
              ),

            if (photoUrl.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  photoUrl,
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Text('फोटो देखाउन सकिएन'),
                ),
              ),
            ],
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
                'assets/images/logo (1).jpg',
                width: 42,
                height: 42,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const CircleAvatar(
                  radius: 21,
                  child: Icon(Icons.forum),
                ),
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'Bichar',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),

            // Settings र Samvad आइकन
            Transform.translate(
              offset: const Offset(0, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Settings',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsPage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 26,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SamvadPage(),
                        ),
                      );
                    },
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFE50914),
                                width: 2,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 7,
                            bottom: 9,
                            child: Container(
                              width: 19,
                              height: 15,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1565C0),
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.more_horiz,
                                  color: Colors.white,
                                  size: 13,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 7,
                            top: 9,
                            child: Container(
                              width: 21,
                              height: 16,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE50914),
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.more_horiz,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      if (isTypingOpinion) ...[
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            child: buildOpinionPostPreview(),
          ),
        ),
        SafeArea(
          top: false,
          child: buildComposer(),
        ),
      ] else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 7),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Welcome, ${user?.displayName ?? 'User'}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: InkWell(
            onTap: openComposer,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.edit, color: Colors.red, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'What is on your mind? Voice it...',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (composerVisible) buildComposer(),
        const Padding(
          padding: EdgeInsets.fromLTRB(14, 8, 14, 5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Voices',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('पोस्ट लोड गर्न समस्या भयो।'),
                );
              }

              final posts = snapshot.data?.docs ?? [];

              if (posts.isEmpty) {
                return const Center(
                  child: Text(
                    'अहिलेसम्म कुनै Voice छैन।\nपहिलो विचार तपाईं राख्नुहोस्!',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];

                  return PostCard(
                    post: post,
                    onAgree: (agreedBy) =>
                        toggleAgree(post.reference, agreedBy),
                    onOpinion: () =>
                        openOpinionComposer(post.id),
                    onSpread: (text) =>
                        spreadPost(post.reference, text),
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


 // खण्ड ३: SAMVAD PAGE

class SamvadPage extends StatefulWidget {
  SamvadPage({super.key});

  @override
  State<SamvadPage> createState() => _SamvadPageState();
}

class _SamvadPageState extends State<SamvadPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  final TextEditingController searchController =
      TextEditingController();

  bool showNewChat = false;
  String searchText = '';
  int selectedTab = 0;

  static const Color red = Color(0xFFE50914);
  static const Color blue = Color(0xFF1565C0);
  static const Color dark = Color(0xFF101827);

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // 1. CONVERSATION ID

  String conversationId(String otherUid) {
    final ids = [uid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // 2. OPEN CHAT

  Future<void> openChat(
    BuildContext context,
    String otherUid,
    String name,
    String photoUrl,
  ) async {
    final id = conversationId(otherUid);
    final ref = db.collection('conversations').doc(id);

    try {
      final doc = await ref.get();

      if (!doc.exists) {
        await ref.set({
          'members': [uid, otherUid],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SamvadChatPage(
            conversationId: id,
            otherUid: otherUid,
            otherName: name,
            otherPhotoUrl: photoUrl,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('संवाद खोल्न समस्या भयो: $e')),
      );
    }
  }

  // 3. USER TILE

  Widget userTile(BuildContext context, String otherUid) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: db.collection('publicProfiles').doc(otherUid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('लोड हुँदैछ...'),
          );
        }

        final data = snapshot.data!.data();

        if (data == null) return const SizedBox.shrink();

        final name = (data['name'] ?? 'User').toString();
        final photoUrl = (data['photoUrl'] ?? '').toString();

        if (searchText.isNotEmpty &&
            !name.toLowerCase().contains(
              searchText.toLowerCase(),
            )) {
          return const SizedBox.shrink();
        }

        return ListTile(
          leading: CircleAvatar(
            backgroundImage:
                photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
            child: photoUrl.isEmpty
                ? const Icon(Icons.person)
                : null,
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text('Follow गरेको प्रयोगकर्ता'),
          trailing: const Icon(
            Icons.chat_bubble_outline,
            color: red,
          ),
          onTap: () => openChat(
            context,
            otherUid,
            name,
            photoUrl,
          ),
        );
      },
    );
  }

  // 4. NEW CHAT / CONTACTS

  Widget buildNewChat() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchText = value);
            },
            decoration: InputDecoration(
              hintText: 'प्रयोगकर्ता खोज्नुहोस्...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: db
                .collection('follows')
                .where('followerUid', isEqualTo: uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('प्रयोगकर्ता लोड गर्न समस्या भयो।'),
                );
              }

              final follows = snapshot.data?.docs ?? [];

              if (follows.isEmpty) {
                return const Center(
                  child: Text(
                    'तपाईंले Follow गरेको प्रयोगकर्ता छैन।',
                  ),
                );
              }

              return ListView.builder(
                itemCount: follows.length,
                itemBuilder: (context, index) {
                  final otherUid =
                      follows[index].data()['followingUid'];

                  return userTile(context, otherUid);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // 5. CHAT LIST

  Widget buildChatList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('conversations')
          .where('members', arrayContains: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text('Chat लोड गर्न समस्या भयो।'),
          );
        }

        final chats = snapshot.data?.docs.toList() ?? [];

        chats.sort((a, b) {
          final aTime =
              a.data()['lastMessageAt'] ?? a.data()['createdAt'];
          final bTime =
              b.data()['lastMessageAt'] ?? b.data()['createdAt'];

          if (aTime is Timestamp && bTime is Timestamp) {
            return bTime.compareTo(aTime);
          }
          if (aTime is Timestamp) return -1;
          if (bTime is Timestamp) return 1;
          return 0;
        });

        if (chats.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 55,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text(
                  'अहिलेसम्म कुनै संवाद छैन।',
                  style: TextStyle(fontSize: 16),
                ),
                Text('New Chat थिचेर संवाद सुरु गर्नुहोस्।'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final data = chats[index].data();

            final members = List<String>.from(
              data['members'] ?? [],
            );

            final otherUid = members.firstWhere(
              (id) => id != uid,
              orElse: () => '',
            );

            if (otherUid.isEmpty) {
              return const SizedBox.shrink();
            }

            return FutureBuilder<
                List<DocumentSnapshot<Map<String, dynamic>>>>(
              future: Future.wait([
                db.collection('publicProfiles').doc(otherUid).get(),
                db.collection('users').doc(otherUid).get(),
              ]),
              builder: (context, profileSnapshot) {
                if (!profileSnapshot.hasData) {
                  return const ListTile(
                    title: Text('लोड हुँदैछ...'),
                  );
                }

                if (profileSnapshot.hasError) {
                  return const ListTile(
                    title: Text('प्रोफाइल लोड गर्न समस्या भयो।'),
                  );
                }

                final publicProfile =
                    profileSnapshot.data![0].data() ?? {};

                final userProfile =
                    profileSnapshot.data![1].data() ?? {};

                final name = (
                  publicProfile['name'] ??
                  userProfile['name'] ??
                  userProfile['displayName'] ??
                  'नाम उपलब्ध छैन'
                ).toString();

                final photoUrl = (
                  publicProfile['photoUrl'] ??
                  userProfile['photoUrl'] ??
                  ''
                ).toString();

                if (searchText.isNotEmpty &&
                    !name.toLowerCase().contains(
                      searchText.toLowerCase(),
                    )) {
                  return const SizedBox.shrink();
                }

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    data['lastMessage'] ?? 'संवाद सुरु गर्नुहोस्',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
                  onTap: () => openChat(
                    context,
                    otherUid,
                    name,
                    photoUrl,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // 6. SEARCH BAR

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() => searchText = value);
        },
        decoration: InputDecoration(
          hintText: 'संवाद खोज्नुहोस्...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // 7. GRADIENT NEW CHAT ICON

  Widget buildNewChatIcon() {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        setState(() {
          showNewChat = !showNewChat;
          selectedTab = showNewChat ? 2 : 0;
          searchText = '';
          searchController.clear();
        });
      },
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [red, Color(0xFF8E24AA), blue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: blue.withOpacity(0.25),
              blurRadius: 9,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.add_comment_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
      ),
    );
  }

  // 8. BOTTOM NAVIGATION ITEM

  Widget navItem(
    IconData icon,
    String label,
    int index,
  ) {
    final active = selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          FocusScope.of(context).unfocus();

          if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsPage(),
              ),
            );
            return;
          }

          setState(() {
            selectedTab = index;
            showNewChat = index == 2 || index == 3;
            searchText = '';
            searchController.clear();
          });
        },
        child: SizedBox(
          height: 66,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (index == 2)
                Container(
                  width: 49,
                  height: 49,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [red, Color(0xFF8E24AA), blue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: red.withOpacity(0.25),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_comment_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                )
              else
                Icon(
                  icon,
                  color: active ? red : Colors.white,
                  size: 23,
                ),
              if (index != 2)
                const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: active ? Colors.white : Colors.white70,
                  fontWeight:
                      active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 9. BOTTOM NAVIGATION BAR

  
Widget buildBottomBar() {
  return SafeArea(
    top: false,
    child: Container(
      height: 76,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: const BoxDecoration(
        color: dark,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(23),
        ),
        border: Border(
          top: BorderSide(
            color: Color(0xFF263B5A),
            width: 1.5,
          ),
        ),
      ),
      child: Row(
        children: [
          navItem(Icons.chat_bubble_rounded, 'Chats', 0),
          navItem(Icons.call_rounded, 'Calls', 1),
          navItem(Icons.add_comment_rounded, 'New Chat', 2),
          navItem(Icons.contacts_rounded, 'Contacts', 3),
          navItem(Icons.settings_rounded, 'Settings', 4),
        ],
      ),
    ),
  );
}


  // 10. MAIN BUILD

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Samvad',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: buildNewChatIcon()),
          ),
        ],
      ),
      body: selectedTab == 1
          ? const Center(
              child: Text(
                'Calls सुविधा चाँडै उपलब्ध हुनेछ।',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              children: [
                if (!showNewChat) buildSearchBar(),
                Expanded(
                  child: showNewChat
                      ? buildNewChat()
                      : buildChatList(),
                ),
              ],
            ),
      bottomNavigationBar:
          MediaQuery.of(context).viewInsets.bottom > 0
              ? null
              : buildBottomBar(),
    );
  }
}


// खण्ड ४: SAMVAD REAL-TIME CHAT
class SamvadChatPage extends StatefulWidget {
  final String conversationId;
  final String otherUid;
  final String otherName;
  final String otherPhotoUrl;

  const SamvadChatPage({
    super.key,
    required this.conversationId,
    required this.otherUid,
    required this.otherName,
    required this.otherPhotoUrl,
  });

  @override
  State<SamvadChatPage> createState() =>
      _SamvadChatPageState();
}

class _SamvadChatPageState extends State<SamvadChatPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final TextEditingController messageController =
      TextEditingController();

  bool sending = false;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty || sending) return;

    setState(() {
      sending = true;
    });

    try {
      final conversation = db
          .collection('conversations')
          .doc(widget.conversationId);

      final batch = db.batch();

      final message = conversation.collection('messages').doc();

      batch.set(message, {
        'senderId': uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.update(conversation, {
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': uid,
      });

      await batch.commit();

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('सन्देश पठाउन समस्या भयो: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          sending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = db
        .collection('conversations')
        .doc(widget.conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage:
                  widget.otherPhotoUrl.isNotEmpty
                      ? NetworkImage(widget.otherPhotoUrl)
                      : null,
              child: widget.otherPhotoUrl.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.otherName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: messages,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('सन्देश लोड गर्न समस्या भयो।'),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text('संवाद सुरु गर्नुहोस्।'),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = data['senderId'] == uid;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width * 0.75,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: mine
                              ? Colors.red
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(
                            color: mine
                                ? Colors.white
                                : Colors.black,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 5, 9, 5),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'सन्देश लेख्नुहोस्...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: sending ? null : sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.red,
                      size: 29,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// खण्ड ५: POST CARD, AGREE, OPINION र SPREAD
// POST CARD
// ==========================================

class PostCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> post;
  final ValueChanged<List<String>> onAgree;
  final VoidCallback onOpinion;
  final ValueChanged<String> onSpread;

  const PostCard({
    super.key,
    required this.post,
    required this.onAgree,
    required this.onOpinion,
    required this.onSpread,
  });

  // EDIT POST

  Future<void> editPost(BuildContext context) async {
    final controller = TextEditingController(
      text: post.data()['text']?.toString() ?? '',
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Voice'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            maxLength: 2000,
            decoration: const InputDecoration(
              hintText: 'Edit your voice...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == null || result.isEmpty) return;

    try {
      await post.reference.update({
        'text': result,
      });
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('पोस्ट Edit गर्न सकिएन'),
          ),
        );
      }
    }
  }

  // ==========================================
  // DELETE POST
  // ==========================================

  Future<void> deletePost(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Voice?'),
          content: const Text(
            'के तपाईं यो पोस्ट हटाउन चाहनुहुन्छ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await post.reference.delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('पोस्ट हटाइयो'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('पोस्ट हटाउन सकिएन'),
          ),
        );
      }
    }
  }

  // TIME AGO

  String timeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = post.data();

    final user = FirebaseAuth.instance.currentUser;
    final currentUid = user?.uid ?? '';

    final postUid = data['uid']?.toString() ?? '';
    final name = data['name']?.toString() ?? 'User';
    final createdAt = data['createdAt'] is Timestamp
        ? (data['createdAt'] as Timestamp).toDate()
        : null;
    final text = data['text']?.toString() ?? '';
    final photoPath = data['photoPath']?.toString() ?? '';
    final photoUrl = data['photoUrl']?.toString() ?? '';

    final agreedBy = data['agreedBy'] is List
        ? List<String>.from(data['agreedBy'])
        : <String>[];

    final hasAgreed = agreedBy.contains(currentUid);
    final isOwner = currentUid == postUid;
    final followId = '${currentUid}_$postUid';

    final hasPhoto = photoUrl.isNotEmpty ||
        (photoPath.isNotEmpty && File(photoPath).existsSync());

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // USER INFORMATION

            Row(
              children: [
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('publicProfiles')
                      .doc(postUid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final profileData = snapshot.data?.data();

                    final photoUrl =
                        profileData?['photoUrl']?.toString() ?? '';

                    final photoBase64 =
                        profileData?['photoBase64']?.toString() ?? '';

                    ImageProvider? profileImage;

                    if (photoBase64.isNotEmpty) {
                      try {
                        profileImage = MemoryImage(
                          base64Decode(photoBase64),
                        );
                      } catch (_) {
                        profileImage = null;
                      }
                    } else if (photoUrl.isNotEmpty) {
                      profileImage = NetworkImage(photoUrl);
                    }

                    return CircleAvatar(
                      radius: 21,
                      backgroundColor: const Color(0xFFFFDAD6),
                      backgroundImage: profileImage,
                      child: profileImage == null
                          ? const Icon(
                              Icons.person,
                              color: Colors.brown,
                            )
                          : null,
                    );
                  },
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (createdAt != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          timeAgo(createdAt),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (!isOwner &&
                    currentUid.isNotEmpty &&
                    postUid.isNotEmpty)
                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('follows')
                        .doc(followId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      final isFollowing =
                          snapshot.data?.exists ?? false;

                      final followRef = FirebaseFirestore.instance
                          .collection('follows')
                          .doc(followId);

                      return TextButton(
                        onPressed: () async {
                          try {
                            if (isFollowing) {
                              await followRef.delete();
                            } else {
                              await followRef.set({
                                'followerUid': currentUid,
                                'followingUid': postUid,
                                'createdAt':
                                    FieldValue.serverTimestamp(),
                              });
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Follow गर्न सकिएन'),
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          isFollowing ? 'Following' : 'Follow',
                          style: TextStyle(
                            color: isFollowing ? Colors.grey : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),

                if (isOwner)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        editPost(context);
                      } else if (value == 'delete') {
                        deletePost(context);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 7),

            // POST TEXT

            if (text.isNotEmpty)
              Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                ),
              ),

            // POST PHOTO

            if (hasPhoto) ...[
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: photoUrl.isNotEmpty
                    ? Image.network(
                        photoUrl,
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 100,
                            child: Center(
                              child: Text('फोटो देखाउन सकिएन'),
                            ),
                          );
                        },
                      )
                    : Image.file(
                        File(photoPath),
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 100,
                            child: Center(
                              child: Text('फोटो देखाउन सकिएन'),
                            ),
                          );
                        },
                      ),
              ),
            ],

            const SizedBox(height: 5),

            // AGREE COUNT

            const Divider(height: 12),

            // POST ACTIONS

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => onAgree(agreedBy),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.thumb_up_alt_outlined,
                          color: hasAgreed ? Colors.red : Colors.grey,
                        ),
                        Text(
                          'Agree',
                          style: TextStyle(
                            color: hasAgreed ? Colors.red : Colors.grey,
                          ),
                        ),
                        Text(
                          '${agreedBy.length}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: post.reference
                        .collection('opinions')
                        .snapshots(),
                    builder: (context, snapshot) {
                      final count = snapshot.hasData
                          ? snapshot.data!.docs.length
                          : 0;

                      return TextButton(
                        onPressed: onOpinion,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline,
                              color: Colors.grey,
                            ),
                            const Text(
                              'Opinion',
                              softWrap: false,
                              style: TextStyle(color: Colors.grey),
                            ),
                            Text(
                              '$count',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Expanded(
                  child: TextButton(
                    onPressed: () => onSpread(text),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.share_outlined,
                          color: Colors.grey,
                        ),
                        const Text(
                          'Spread',
                          softWrap: false,
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          '${post.data()['spreadCount'] ?? 0}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 10),

            // RECENT OPINIONS

            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: post.reference
                  .collection('opinions')
                  .orderBy('createdAt', descending: true)
                  .limit(3)
                  .snapshots(),
              builder: (context, opinionSnapshot) {
                if (opinionSnapshot.hasError) {
                  debugPrint(
                    'Opinion Error: ${opinionSnapshot.error}',
                  );

                  return Text(
                    'Opinion त्रुटि: ${opinionSnapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  );
                }

                if (!opinionSnapshot.hasData ||
                    opinionSnapshot.data!.docs.isEmpty) {
                  return const SizedBox.shrink();
                }

                final opinions = opinionSnapshot.data!.docs;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Opinions',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 8),

                    ...opinions.map((opinion) {
                      final opinionData = opinion.data();

                      final opinionName =
                          opinionData['name']?.toString() ?? 'User';

                      final opinionText =
                          opinionData['text']?.toString() ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                              stream: FirebaseFirestore.instance
                                  .collection('publicProfiles')
                                  .doc(
                                    opinionData['uid']?.toString() ?? '',
                                  )
                                  .snapshots(),
                              builder: (context, snapshot) {
                                final profileData =
                                    snapshot.data?.data();

                                final photoUrl =
                                    profileData?['photoUrl']?.toString() ??
                                        '';

                                final photoBase64 =
                                    profileData?['photoBase64']?.toString() ??
                                        '';

                                ImageProvider? profileImage;

                                if (photoBase64.isNotEmpty) {
                                  try {
                                    profileImage = MemoryImage(
                                      base64Decode(photoBase64),
                                    );
                                  } catch (_) {
                                    profileImage = null;
                                  }
                                } else if (photoUrl.isNotEmpty) {
                                  profileImage = NetworkImage(photoUrl);
                                }
                                  return CircleAvatar(
                                  radius: 15,
                                  backgroundColor:
                                      const Color(0xFFFFDAD6),
                                  backgroundImage: profileImage,
                                  child: profileImage == null
                                      ? const Icon(
                                          Icons.person,
                                          size: 17,
                                          color: Colors.brown,
                                        )
                                      : null,
                                );
                              },
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opinionName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    opinionText,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// POST CARD समाप्त
// ==========================================

// खण्ड ६: VOICE IT र OPINION PAGES
// VOICE IT PAGE
// ==========================================

class VoiceItPage extends StatefulWidget {
  const VoiceItPage({super.key});

  @override
  State<VoiceItPage> createState() => _VoiceItPageState();
}

class _VoiceItPageState extends State<VoiceItPage> {
  final controller = TextEditingController();
  final ImagePicker picker = ImagePicker();

  XFile? selectedImage;
  bool loading = false;
  bool isPickingPhoto = false;

  Future<void> pickImage() async {
    if (loading || isPickingPhoto) return;

    setState(() {
      isPickingPhoto = true;
    });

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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('फोटो छान्न सकिएन'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isPickingPhoto = false;
        });
      }
    }
  }

  void submit() {
    if (loading) return;

    final text = controller.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('पहिले आफ्नो विचार लेख्नुहोस्'),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    Navigator.pop(context, {
      'text': text,
      'photoPath': selectedImage?.path,
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice It'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              maxLines: 8,
              maxLength: 2000,
              decoration: const InputDecoration(
                hintText: 'Share your thoughts...',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: loading || isPickingPhoto
                  ? null
                  : pickImage,
              icon: isPickingPhoto
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.photo_library_outlined,
                      color: Colors.red,
                    ),
              label: Text(
                isPickingPhoto
                    ? 'Selecting Photo...'
                    : 'Add Photo from Gallery',
              ),
            ),

            if (selectedImage != null) ...[
              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(selectedImage!.path),
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),

              TextButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        setState(() {
                          selectedImage = null;
                        });
                      },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove Photo'),
              ),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading || isPickingPhoto
                  ? null
                  : submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('VOICE IT'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// OPINION PAGE
// ==========================================

class OpinionPage extends StatefulWidget {
  const OpinionPage({super.key});

  @override
  State<OpinionPage> createState() => _OpinionPageState();
}

class _OpinionPageState extends State<OpinionPage> {
  final controller = TextEditingController();
  bool isSubmitting = false;

  void submit() {
    if (isSubmitting) return;

    final text = controller.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('पहिले आफ्नो Opinion लेख्नुहोस्'),
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    Navigator.pop(context, text);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Opinion'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              maxLines: 7,
              maxLength: 1500,
              decoration: const InputDecoration(
                hintText: 'Write your opinion...',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('SUBMIT OPINION'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// खण्ड ६ समाप्त
// ==========================================

// खण्ड ७: IDENTITY, ABOUT ME र FOLLOW LIST
// IDENTITY PAGE
// ==========================================

class IdentityPage extends StatefulWidget {
  const IdentityPage({super.key});

  @override
  State<IdentityPage> createState() => _IdentityPageState();
}

class _IdentityPageState extends State<IdentityPage> {
  final ImagePicker picker = ImagePicker();
  bool isPickingPhoto = false;

  late Future<Directory> directoryFuture;

  @override
  void initState() {
    super.initState();
    directoryFuture = getApplicationDocumentsDirectory();
  }

  // PICK PROFILE PHOTO

  Future<void> pickProfilePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || isPickingPhoto) return;

    setState(() {
      isPickingPhoto = true;
    });

    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 512,
        maxHeight: 512,
      );

      if (image == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final photoPath =
          '${directory.path}/profile_${user.uid}.jpg';

      await File(image.path).copy(photoPath);

      final photoBytes = await File(photoPath).readAsBytes();

      if (photoBytes.length > 500 * 1024) {
        throw Exception('Photo size is too large');
      }

      final photoBase64 = base64Encode(photoBytes);

      await FirebaseFirestore.instance
          .collection('publicProfiles')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': user.displayName ?? 'User',
        'photoBase64': photoBase64,
      }, SetOptions(merge: true));

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('प्रोफाइल फोटो सुरक्षित भयो'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('फोटो सुरक्षित गर्न सकिएन: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPickingPhoto = false;
        });
      }
    }
  }

  // EDIT ABOUT ME

  Future<void> editAboutMe(String oldAboutMe) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final controller = TextEditingController(
      text: oldAboutMe,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('About Me'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText: 'आफ्नो बारेमा लेख्नुहोस्...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || result == null) return;

    try {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();

      batch.set(
        firestore.collection('users').doc(user.uid),
        {'aboutMe': result},
        SetOptions(merge: true),
      );

      batch.set(
        firestore.collection('publicProfiles').doc(user.uid),
        {
          'uid': user.uid,
          'name': user.displayName ?? 'User',
          'aboutMe': result,
        },
        SetOptions(merge: true),
      );

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('About Me सुरक्षित भयो'),
          ),
        );
      }
    } catch (e) {
      debugPrint('About Me Error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('सुरक्षित गर्न सकिएन: $e'),
          ),
        );
      }
    }
  }

  // PROFILE STATISTICS

  Widget buildStat(
    String number,
    String label, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('Login गर्नुहोस्'),
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (userSnapshot.hasError) {
          return const Center(
            child: Text('Profile खोल्न समस्या भयो'),
          );
        }

        final data = userSnapshot.data?.data() ?? {};

        final name = data['name']?.toString() ??
            user.displayName ??
            'User';

        final email = data['email']?.toString() ??
            user.email ??
            '';

        final aboutMe =
            data['aboutMe']?.toString() ?? '';

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('posts')
              .where('uid', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, postSnapshot) {
            final posts = postSnapshot.data?.docs ?? [];

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('follows')
                  .where('followingUid', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, followerSnapshot) {
                final followers =
                    followerSnapshot.data?.docs.length ?? 0;

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('follows')
                      .where('followerUid', isEqualTo: user.uid)
                      .snapshots(),
                  builder: (context, followingSnapshot) {
                    final following =
                        followingSnapshot.data?.docs.length ?? 0;

                    return FutureBuilder<Directory>(
                      future: directoryFuture,
                      builder: (context, directorySnapshot) {
                        final savedPhotoPath =
                            directorySnapshot.hasData
                                ? '${directorySnapshot.data!.path}/profile_${user.uid}.jpg'
                                : '';

                        final hasPhoto =
                            savedPhotoPath.isNotEmpty &&
                            File(savedPhotoPath).existsSync();

                        return ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            const SizedBox(height: 20),

                            // PROFILE PHOTO

                            Center(
                              child: GestureDetector(
                                onTap: isPickingPhoto
                                    ? null
                                    : pickProfilePhoto,
                                child: Stack(
                                  children: [
                                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                                      stream: FirebaseFirestore.instance
                                          .collection('publicProfiles')
                                          .doc(user.uid)
                                          .snapshots(),
                                      builder: (context, profileSnapshot) {
                                        final profile =
                                            profileSnapshot.data?.data() ?? {};

                                        final encoded =
                                            profile['photoBase64']?.toString() ?? '';

                                        final cloudUrl =
                                            profile['photoUrl']?.toString() ?? '';

                                        ImageProvider? image;

                                        if (encoded.isNotEmpty) {
                                          try {
                                            image = MemoryImage(
                                              base64Decode(encoded),
                                            );
                                          } catch (_) {}
                                        }

                                        image ??= cloudUrl.isNotEmpty
                                            ? NetworkImage(cloudUrl)
                                            : null;

                                        image ??= hasPhoto
                                            ? FileImage(File(savedPhotoPath))
                                            : null;

                                        return CircleAvatar(
                                          radius: 48,
                                          backgroundColor:
                                              const Color(0xFFFFDAD6),
                                          backgroundImage: image,
                                          child: image == null
                                              ? const Icon(
                                                  Icons.person,
                                                  size: 55,
                                                  color: Colors.brown,
                                                )
                                              : null,
                                        );
                                      },
                                    ),

                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: CircleAvatar(
                                        radius: 17,
                                        backgroundColor: Colors.red,
                                        child: isPickingPhoto
                                            ? const Padding(
                                                padding: EdgeInsets.all(8),
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.camera_alt,
                                                size: 19,
                                                color: Colors.white,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Center(
                              child: Text(
                                'Change Profile Photo',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // NAME

                            Center(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),

                            Center(
                              child: Text(
                                email,
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            // PROFILE STATISTICS

                            Card(
                              elevation: 1,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                child: Row(
                                  children: [
                                    buildStat(
                                      postSnapshot.hasError
                                          ? '—'
                                          : posts.length.toString(),
                                      'Voices',
                                    ),
                                    buildStat(
                                      followerSnapshot.hasError
                                          ? '—'
                                          : followers.toString(),
                                      'Followers',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                FollowUsersPage(
                                              isFollowers: true,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    buildStat(
                                      followingSnapshot.hasError
                                          ? '—'
                                          : following.toString(),
                                      'Following',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                FollowUsersPage(
                                              isFollowers: false,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // ABOUT ME

                            Card(
                              elevation: 1,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'About Me',
                                            style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            editAboutMe(aboutMe);
                                          },
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      aboutMe.isEmpty
                                          ? 'आफ्नो बारेमा केही लेख्नुहोस्।'
                                          : aboutMe,
                                      style: TextStyle(
                                        color: aboutMe.isEmpty
                                            ? Colors.grey
                                            : Colors.black87,
                                        fontSize: 15,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),

                            // MY VOICES

                            const Text(
                              'My Voices',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            if (postSnapshot.hasError)
                              const Text(
                                'पोस्ट देखाउन समस्या भयो',
                              )
                            else if (!postSnapshot.hasData)
                              const Center(
                                child: CircularProgressIndicator(),
                              )
                              else if (posts.isEmpty)
                              const Text(
                                'तपाईंले अहिलेसम्म पोस्ट गर्नुभएको छैन।',
                              )
                            else
                              ...posts.map((post) {
                                final postData = post.data();

                                return Card(
                                  margin: const EdgeInsets.only(
                                    bottom: 10,
                                  ),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.forum_outlined,
                                      color: Colors.red,
                                    ),
                                    title: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if ((postData['text']
                                                    ?.toString() ??
                                                '')
                                            .isNotEmpty)
                                          Text(
                                            postData['text'].toString(),
                                            maxLines: 4,
                                            overflow: TextOverflow.ellipsis,
                                          ),

                                        if ((postData['photoUrl']
                                                        ?.toString() ??
                                                    '')
                                                .isNotEmpty ||
                                            ((postData['photoPath']
                                                            ?.toString() ??
                                                        '')
                                                    .isNotEmpty &&
                                                File(postData['photoPath']
                                                        .toString())
                                                    .existsSync())) ...[
                                          const SizedBox(height: 8),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(9),
                                            child: (postData['photoUrl']
                                                            ?.toString() ??
                                                        '')
                                                    .isNotEmpty
                                                ? Image.network(
                                                    postData['photoUrl']
                                                        .toString(),
                                                    width: double.infinity,
                                                    height: 150,
                                                    fit: BoxFit.contain,
                                                    errorBuilder:
                                                        (_, __, ___) =>
                                                            const SizedBox(
                                                      height: 70,
                                                      child: Center(
                                                        child: Text(
                                                          'फोटो देखाउन सकिएन',
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : Image.file(
                                                    File(postData['photoPath']
                                                        .toString()),
                                                    width: double.infinity,
                                                    height: 150,
                                                    fit: BoxFit.contain,
                                                  ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

// ==========================================
// FOLLOW USERS PAGE
// ==========================================
class FollowUsersPage extends StatelessWidget {
  final bool isFollowers;

  const FollowUsersPage({
    super.key,
    required this.isFollowers,
  });

  @override
  Widget build(BuildContext context) {
    final currentUid =
        FirebaseAuth.instance.currentUser?.uid;

    if (currentUid == null) {
      return const Scaffold(
        body: Center(child: Text('Login गर्नुहोस्')),
      );
    }

    final query = FirebaseFirestore.instance
        .collection('follows')
        .where(
          isFollowers ? 'followingUid' : 'followerUid',
          isEqualTo: currentUid,
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isFollowers ? 'Followers' : 'Following',
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('सूची खोल्न समस्या भयो'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Text(
                isFollowers
                    ? 'अहिलेसम्म कसैले Follow गरेको छैन।'
                    : 'अहिलेसम्म कसैलाई Follow गर्नुभएको छैन।',
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final followData = docs[index].data();

              final targetUid = isFollowers
                  ? followData['followerUid']
                  : followData['followingUid'];

              if (targetUid == null) {
                return const SizedBox.shrink();
              }

              final followRef = FirebaseFirestore.instance
                  .collection('follows')
                  .doc('${currentUid}_$targetUid');

              return StreamBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('publicProfiles')
                    .doc(targetUid)
                    .snapshots(),
                builder: (context, profileSnapshot) {
                  final profile =
                      profileSnapshot.data?.data() ?? {};

                  final name =
                      profile['name']?.toString() ?? 'User';

                  final photoBase64 =
                      profile['photoBase64']?.toString() ?? '';

                  ImageProvider? photo;

                  try {
                    if (photoBase64.isNotEmpty) {
                      photo = MemoryImage(
                        base64Decode(photoBase64),
                      );
                    }
                  } catch (_) {}

                  return StreamBuilder<
                      DocumentSnapshot<Map<String, dynamic>>>(
                    stream: followRef.snapshots(),
                    builder: (context, followSnapshot) {
                      final isFollowing =
                          followSnapshot.data?.exists ?? false;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: photo,
                          child: photo == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            try {
                              if (isFollowing) {
                                await followRef.delete();
                              } else {
                                await followRef.set({
                                  'followerUid': currentUid,
                                  'followingUid': targetUid,
                                  'createdAt':
                                      FieldValue.serverTimestamp(),
                                });
                              }
                            } catch (e) {
                              debugPrint('Follow Error: $e');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isFollowing
                                ? Colors.grey.shade300
                                : Colors.red,
                            foregroundColor: isFollowing
                                ? Colors.black
                                : Colors.white,
                          ),
                          child: Text(
                            isFollowing
                                ? 'Following'
                                : 'Follow Back',
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// खण्ड ७ समाप्त
// ==========================================

// खण्ड ८: SETTINGS र ACCOUNT

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // EDIT IDENTITY

  Future<void> editIdentity(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final controller = TextEditingController(
      text: user.displayName ?? '',
    );

    try {
      final result = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Edit Identity'),
            content: TextField(
              controller: controller,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = controller.text.trim();
                  if (name.isEmpty) return;

                  Navigator.pop(dialogContext, name);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      if (!context.mounted || result == null) return;

      await user.updateDisplayName(result);

      final firestore = FirebaseFirestore.instance;

      await firestore
          .collection('users')
          .doc(user.uid)
          .set({
        'name': result,
      }, SetOptions(merge: true));

      await firestore
          .collection('publicProfiles')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': result,
      }, SetOptions(merge: true));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('नाम परिवर्तन भयो'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('नाम परिवर्तन गर्न सकिएन'),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  // CHANGE PASSWORD

  Future<void> changePassword(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;

    if (email == null || email.isEmpty) return;

    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: email);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password Reset Email पठाइयो'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email पठाउन सकिएन'),
        ),
      );
    }
  }

  // LOGOUT

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'के तपाईं Logout गर्न चाहनुहुन्छ?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout गर्न सकिएन'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'ACCOUNT',
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit Identity'),
            subtitle: const Text('Change your name'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => editIdentity(context),
          ),

          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            subtitle: const Text('Reset password through email'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => changePassword(context),
          ),

          const Divider(height: 30),

          const Text(
            'PRIVACY',
            style: TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Privacy Settings'),
            subtitle: Text(
              'Privacy information and policies',
            ),
          ),

          const Divider(height: 30),

          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// खण्ड ८ समाप्त
// ==========================================

// खण्ड ९: EXPLORE र PEOPLE / VOICES
// EXPLORE PAGE

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Material(
            color: Colors.black,
            child: TabBar(
              tabs: [
                Tab(text: 'People'),
                Tab(text: 'Voices'),
              ],
              indicatorColor: Colors.red,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                ExplorePeopleTab(),
                ExploreVoicesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// EXPLORE PEOPLE

class ExplorePeopleTab extends StatelessWidget {
  const ExplorePeopleTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('publicProfiles')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('People देखाउन समस्या भयो'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final profiles = snapshot.data!.docs;

        if (profiles.isEmpty) {
          return const Center(
            child: Text('कुनै People भेटिएन'),
          );
        }

        return ListView.builder(
          itemCount: profiles.length,
          itemBuilder: (context, index) {
            final profile = profiles[index].data();

            final name = profile['name']?.toString() ?? 'User';
            final aboutMe = profile['aboutMe']?.toString() ?? '';

            final photoUrl =
                profile['photoUrl']?.toString() ?? '';

            final photoBase64 =
                profile['photoBase64']?.toString() ?? '';

            ImageProvider? profileImage;

            if (photoBase64.isNotEmpty) {
              try {
                profileImage = MemoryImage(
                  base64Decode(photoBase64),
                );
              } catch (_) {
                profileImage = null;
              }
            } else if (photoUrl.isNotEmpty) {
              profileImage = NetworkImage(photoUrl);
            }

            return ListTile(
              leading: CircleAvatar(
                backgroundImage: profileImage,
                child: profileImage == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(name),
              subtitle: aboutMe.isNotEmpty
                  ? Text(
                      aboutMe,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                  : const Text('No bio'),
            );
          },
        );
      },
    );
  }
}

// EXPLORE VOICES

class ExploreVoicesTab extends StatelessWidget {
  const ExploreVoicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Voices देखाउन समस्या भयो'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Center(
            child: Text('कुनै Voices भेटिएन'),
          );
        }

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index].data();

            final name = post['name']?.toString() ?? 'User';
            final text = post['text']?.toString() ?? '';

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(name),
                subtitle: Text(text),
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// खण्ड ९ समाप्त
// ==========================================

// ======================================================
// खण्ड १०: TOP DEBATES र ACTIVITY
// ======================================================

// TOP DEBATES PAGE

class TopDebatesPage extends StatelessWidget {
  const TopDebatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Top Debates देखाउन समस्या भयो'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final posts = snapshot.data!.docs.toList();

        posts.sort((a, b) {
          final aCount = a.data()['agreedBy'] is List
              ? (a.data()['agreedBy'] as List).length
              : 0;

          final bCount = b.data()['agreedBy'] is List
              ? (b.data()['agreedBy'] as List).length
              : 0;

          return bCount.compareTo(aCount);
        });

        if (posts.isEmpty) {
          return const Center(
            child: Text('कुनै Voices भेटिएन'),
          );
        }

        return ListView.builder(
          itemCount: posts.length,
          padding: const EdgeInsets.symmetric(vertical: 5),
          itemBuilder: (context, index) {
            final data = posts[index].data();

            final name = data['name']?.toString() ?? 'User';
            final text = data['text']?.toString() ?? '';

            final agrees = data['agreedBy'] is List
                ? (data['agreedBy'] as List).length
                : 0;

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              child: ListTile(
                dense: true,
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                ),
                title: Text(name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.thumb_up_alt_outlined,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text('$agrees Agree'),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ======================================================
// ACTIVITY PAGE
// ======================================================

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(
        child: Text('कृपया Login गर्नुहोस्'),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .doc(user.uid)
          .collection('items')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Notification लोड गर्न सकिएन'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final notifications = snapshot.data?.docs ?? [];

        if (notifications.isEmpty) {
          return const Center(
            child: Text(
              'अहिलेसम्म कुनै Notification छैन',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final doc = notifications[index];
            final data = doc.data();

            final isRead = data['isRead'] == true;
            final name = data['fromName'] ?? 'User';
            final message = data['message'] ?? '';
            final type = data['type'] ?? '';

            IconData notificationIcon = Icons.notifications;
            Color iconColor = Colors.red;

            if (type == 'agree') {
              notificationIcon = Icons.thumb_up_alt_outlined;
            } else if (type == 'opinion') {
              notificationIcon = Icons.chat_bubble_outline;
            } else if (type == 'follow') {
              notificationIcon = Icons.person_add_alt_1;
            }

            return ListTile(
              tileColor: isRead
                  ? Colors.white
                  : Colors.red.withValues(alpha: 0.06),
              leading: CircleAvatar(
                backgroundColor: Colors.red.withValues(alpha: 0.12),
                child: Icon(
                  notificationIcon,
                  color: iconColor,
                ),
              ),
              title: Text(
                name,
                style: TextStyle(
                  fontWeight:
                      isRead ? FontWeight.normal : FontWeight.bold,
                ),
              ),
              subtitle: Text(message),
              trailing: isRead
                  ? null
                  : const Icon(
                      Icons.circle,
                      color: Colors.red,
                      size: 10,
                    ),
              onTap: () async {
                if (!isRead) {
                  await doc.reference.update({
                    'isRead': true,
                  });
                }

                final postId = data['postId']?.toString();

                if (postId != null && postId.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notification पढियो'),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

// ======================================================
// खण्ड १० समाप्त
// ======================================================




    
