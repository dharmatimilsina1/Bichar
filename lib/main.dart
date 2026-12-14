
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
// BICHAR - PART 1/10
// MAIN SETUP AND CONFIGURATION
// ==========================================

// ==========================================
// MAIN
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
          centerTitle: false,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE50914),
              width: 1.5,
            ),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE50914),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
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

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFE50914),
              ),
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
// END OF PART 1
// NEXT: LOGIN AND SIGNUP PAGES
// ==========================================


// ==========================================
// BICHAR - PART 2/10
// LOGIN AND SIGNUP
// ==========================================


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

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Email र Password लेख्नुहोस्');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login असफल भयो');
    } catch (e) {
      showMessage('केही समस्या भयो');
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

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        title: const Text(
          'Bichar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,

              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),

              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [

                    const SizedBox(height: 15),

                    Center(
                      child: Image.asset(
                        'assets/images/logo (1).jpg',
                        width: 100,
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Bichar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Your Voice, Your Opinion',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 32),

                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,

                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!loading) login();
                      },

                      decoration: InputDecoration(
                        labelText: 'Password',

                        prefixIcon: const Icon(
                          Icons.lock_outline,
                        ),

                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword =
                                  !obscurePassword;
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

                    Align(
                      alignment: Alignment.centerRight,

                      child: TextButton(
                        onPressed: loading
                            ? null
                            : resetPassword,

                        child: const Text(
                          'Forgot Password?',
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      height: 50,

                      child: ElevatedButton(
                        onPressed: loading ? null : login,

                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,

                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'LOGIN',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [

                        const Flexible(
                          child: Text(
                            "Don't have an account?",
                          ),
                        ),

                        TextButton(
                          onPressed: loading
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const SignupPage(),
                                    ),
                                  );
                                },

                          child: const Text(
                            'Create Account',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),
                  ],
                ),
              ),
            );
          },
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

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> signup() async {

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showMessage('सबै विवरण भर्नुहोस्');
      return;
    }

    if (name.length > 40) {
      showMessage('नाम ४० अक्षरभन्दा कम राख्नुहोस्');
      return;
    }

    if (password.length < 6) {
      showMessage('Password कम्तीमा ६ अक्षरको हुनुपर्छ');
      return;
    }

    FocusScope.of(context).unfocus();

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
        'photoBase64': '',
        'aboutMe': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showMessage('Account सफलतापूर्वक बन्यो');

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      showMessage(e.message ?? 'Signup असफल भयो');

    } on FirebaseException catch (e) {

      showMessage(e.message ?? 'Profile सुरक्षित गर्न सकिएन');

    } catch (e) {

      showMessage('केही समस्या भयो');

    } finally {

      if (mounted) {
        setState(() => loading = false);
      }
    }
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
      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        title: const Text('Create Account'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.all(22),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              const SizedBox(height: 15),

              const Icon(
                Icons.person_add_alt_1_rounded,
                size: 65,
                color: Colors.red,
              ),

              const SizedBox(height: 12),

              const Text(
                'Join Bichar',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 28),

              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,

                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,

                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                textInputAction: TextInputAction.done,

                onSubmitted: (_) {
                  if (!loading) signup();
                },

                decoration: InputDecoration(
                  labelText: 'Password',

                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),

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
                height: 50,

                child: ElevatedButton(
                  onPressed: loading ? null : signup,

                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,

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

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}


// ==========================================
// END OF PART 2/10
// ==========================================


Widget buildComposer() {
  return AnimatedSize(
    duration: const Duration(milliseconds: 200),
    child: Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isOpinion ? 'Write your Opinion' : 'Voice It',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: isSubmitting
                    ? null
                    : () {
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

          // सम्बन्धित पोस्ट Opinion लेख्दा माथि देखाउने
          if (isOpinion && activeOpinionPostId != null)
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .doc(activeOpinionPostId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    !snapshot.data!.exists) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('सम्बन्धित पोस्ट लोड हुँदैछ...'),
                  );
                }

                final post = snapshot.data!.data()!;
                final text = post['text'] ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.red.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.reply,
                            color: Colors.red,
                            size: 17,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Responding to this Voice',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        post['name'] ?? 'User',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (post['photoUrl'] != null &&
                          post['photoUrl'].toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              post['photoUrl'],
                              height: 100,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

          TextField(
            controller: composerController,
            focusNode: composerFocusNode,
            autofocus: false,
            minLines: 2,
            maxLines: 4,
            maxLength: isOpinion ? 1500 : 2000,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: isOpinion
                  ? 'Write your opinion...'
                  : 'What is on your mind? Voice it...',
              filled: true,
              fillColor: Colors.white,
              counterText: '',
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          if (!isOpinion) ...[
            const SizedBox(height: 6),

            Row(
              children: [
                TextButton.icon(
                  onPressed: isSubmitting ? null : pickImage,
                  icon: const Icon(
                    Icons.photo_library_outlined,
                    color: Colors.red,
                  ),
                  label: const Text('Photo'),
                ),

                const Spacer(),

                ElevatedButton(
                  onPressed:
                      isSubmitting ? null : submitComposer,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('VOICE IT'),
                ),
              ],
            ),

            if (selectedImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(selectedImage!.path),
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          setState(() {
                            selectedImage = null;
                          });
                        },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove Photo'),
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: 6),

            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed:
                    isSubmitting ? null : submitComposer,
                child: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('PUBLISH OPINION'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

Widget buildGhar() {
  final user = FirebaseAuth.instance.currentUser;

  return Column(
    children: [
      // Compact Header
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 5, 10, 3),
        child: Row(
          children: [
            Image.asset(
              'assets/images/logo (1).jpg',
              width: 45,
              height: 45,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 8),

            const Text(
              'Bichar',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacer(),

            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Settings',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsPage(),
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.more_horiz,
                          color: Colors.white,
                          size: 13,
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.more_horiz,
                          color: Colors.white,
                          size: 14,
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

      // Welcome
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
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

      // Compact Voice It
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: InkWell(
          onTap: openComposer,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.shade300,
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  color: Colors.red,
                  size: 23,
                ),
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
                Icon(
                  Icons.add_a_photo_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),

      if (composerVisible) buildComposer(),

      // Voices Heading
      const Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, 7),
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

      // Feed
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
                child: CircularProgressIndicator(
                  color: Color(0xFFE50914),
                ),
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
                  'अहिलेसम्म कुनै Voice छैन।\n'
                  'पहिलो विचार तपाईं राख्नुहोस्!',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView.builder(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                12, 0, 12, 12,
              ),
              itemCount: posts.length,

              itemBuilder: (context, index) {
                final post = posts[index];

                return PostCard(
                  post: post,

                  onAgree: (agreedBy) {
                    toggleAgree(
                      post.reference,
                      agreedBy,
                    );
                  },

                  onOpinion: () {
                    openOpinionComposer(post.id);
                  },

                  onSpread: (text) {
                    spreadPost(
                      post.reference,
                      text,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

return Card(
  margin: const EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 5,
  ),
  elevation: 1,
  clipBehavior: Clip.antiAlias,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(13),
  ),
  child: Padding(
    padding: const EdgeInsets.all(11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          

if (hasPhoto) ...[
  const SizedBox(height: 8),

  ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 350,
      ),
      child: SizedBox(
        width: double.infinity,
        child: photoUrl.isNotEmpty
            ? Image.network(
                photoUrl,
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
    ),
  ),
],
          

Row(
  children: [
    Expanded(
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 7),
          minimumSize: const Size(0, 55),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => onAgree(agreedBy),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.thumb_up_alt_outlined,
              size: 20,
              color: hasAgreed ? Colors.red : Colors.grey,
            ),
            const SizedBox(height: 3),
            Text(
              'Agree',
              style: TextStyle(
                fontSize: 12,
                color: hasAgreed ? Colors.red : Colors.grey,
              ),
            ),
            Text(
              '${agreedBy.length}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    ),

    Expanded(
      child: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: post.reference
            .collection('opinions')
            .snapshots(),
        builder: (context, snapshot) {
          final count = snapshot.hasData
              ? snapshot.data!.docs.length
              : 0;

          return TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 7),
              minimumSize: const Size(0, 55),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onOpinion,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 20,
                  color: Colors.grey,
                ),
                const SizedBox(height: 3),
                const Text(
                  'Opinion',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),

    Expanded(
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 7),
          minimumSize: const Size(0, 55),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => onSpread(text),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.share_outlined,
              size: 20,
              color: Colors.grey,
            ),
            const SizedBox(height: 3),
            const Text(
              'Spread',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            Text(
              '${data['spreadCount'] ?? 0}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    ),
  ],
),
 const Divider(
  height: 12,
  thickness: 0.7,
), const SizedBox(height: 5),        

final batch = FirebaseFirestore.instance.batch();

final profileData = {
  'uid': user.uid,
  'name': user.displayName ?? 'User',
  'photoBase64': photoBase64,
};

batch.set(
  FirebaseFirestore.instance
      .collection('publicProfiles')
      .doc(user.uid),
  profileData,
  SetOptions(merge: true),
);

batch.set(
  FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid),
  profileData,
  SetOptions(merge: true),
);

await batch.commit();
          

try {
  final batch = FirebaseFirestore.instance.batch();

  final aboutData = {
    'aboutMe': result,
  };

  batch.set(
    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid),
    aboutData,
    SetOptions(merge: true),
  );

  batch.set(
    FirebaseFirestore.instance
        .collection('publicProfiles')
        .doc(user.uid),
    aboutData,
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
          
