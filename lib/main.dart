import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String defaultUrl =
    'https://192.168.60.200/?autologin=yes&usr=cmonitor&pass=cmonitor';
const String settingsBoxName = 'app_settings';
const String savedUrlKey = 'saved_url';
const MethodChannel remoteChannel = MethodChannel('webview_loading/remote');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await Hive.initFlutter();
  final Box<String> settingsBox = await Hive.openBox<String>(settingsBoxName);
  final String? savedUrl = settingsBox.get(savedUrlKey);

  runApp(MyApp(initialUrl: savedUrl));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.initialUrl});

  final String? initialUrl;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1280, 720),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'Webview Loading',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F766E),
              brightness: Brightness.dark,
            ),
            fontFamily: 'Roboto',
            scaffoldBackgroundColor: const Color(0xFF08111F),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF111827),
              hintStyle: TextStyle(color: Colors.white54, fontSize: 20.sp),
              labelStyle: TextStyle(color: Colors.white70, fontSize: 18.sp),
              errorStyle: TextStyle(fontSize: 14.sp),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(color: Color(0xFF334155)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(color: Color(0xFF334155)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: const BorderSide(
                  color: Color(0xFF2DD4BF),
                  width: 2,
                ),
              ),
            ),
          ),
          home: child,
        );
      },
      child: initialUrl == null || initialUrl!.trim().isEmpty
          ? const UrlInputPage()
          : WebviewPage(url: initialUrl!),
    );
  }
}

class UrlInputPage extends StatefulWidget {
  const UrlInputPage({super.key, this.currentUrl});

  final String? currentUrl;

  @override
  State<UrlInputPage> createState() => _UrlInputPageState();
}

class _UrlInputPageState extends State<UrlInputPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  late final FocusNode _urlFocusNode;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: widget.currentUrl?.trim().isNotEmpty == true
          ? widget.currentUrl!.trim()
          : defaultUrl,
    );
    _urlFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _urlFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  Future<void> _saveAndOpen() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    final String url = _normalizeUrl(_urlController.text);
    final Box<String> settingsBox = Hive.box<String>(settingsBoxName);
    await settingsBox.put(savedUrlKey, url);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => WebviewPage(url: url)),
    );
  }

  String? _validateUrl(String? value) {
    final String normalized = _normalizeUrl(value ?? '');
    final Uri? uri = Uri.tryParse(normalized);

    if (normalized.isEmpty) {
      return 'URL dite hobe';
    }
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Valid URL din, example: https://192.168.60.200';
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return 'Only http ba https URL support kora hoy';
    }
    return null;
  }

  String _normalizeUrl(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(color: Color(0xFF08111F)),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 820.w),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 48.w),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(
                      Icons.tv_rounded,
                      color: const Color(0xFF2DD4BF),
                      size: 72.sp,
                    ),
                    SizedBox(height: 22.h),
                    Text(
                      'TV Web Launcher',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'URL set kore submit korun. Next boot theke app direct fullscreen webview open korbe.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFCBD5E1),
                        fontSize: 20.sp,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 38.h),
                    TextFormField(
                      controller: _urlController,
                      focusNode: _urlFocusNode,
                      validator: _validateUrl,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      style: TextStyle(color: Colors.white, fontSize: 22.sp),
                      cursorColor: const Color(0xFF2DD4BF),
                      onFieldSubmitted: (_) => _saveAndOpen(),
                      decoration: InputDecoration(
                        labelText: 'Website URL',
                        prefixIcon: Icon(
                          Icons.link_rounded,
                          color: const Color(0xFF2DD4BF),
                          size: 28.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 26.h),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _saveAndOpen,
                      icon: _isSaving
                          ? SizedBox.square(
                              dimension: 22.sp,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            )
                          : Icon(Icons.open_in_browser_rounded, size: 26.sp),
                      label: Text(
                        _isSaving ? 'Opening...' : 'Submit',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF334155),
                        minimumSize: Size.fromHeight(62.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WebviewPage extends StatefulWidget {
  const WebviewPage({super.key, required this.url});

  final String url;

  @override
  State<WebviewPage> createState() => _WebviewPageState();
}

class _WebviewPageState extends State<WebviewPage> {
  late final WebViewController _controller;
  final FocusNode _remoteFocusNode = FocusNode();
  Timer? _openSettingsTimer;
  bool _settingsOpening = false;
  int _loadingProgress = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() => _loadingProgress = progress);
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loadingProgress = 100);
            }
          },
          onSslAuthError: (SslAuthError error) {
            error.proceed();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _remoteFocusNode.requestFocus();
      }
    });

    remoteChannel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'openSettings') {
        _openSettings();
      }
    });
  }

  @override
  void dispose() {
    _openSettingsTimer?.cancel();
    remoteChannel.setMethodCallHandler(null);
    _remoteFocusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    final bool isSelectKey =
        event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter ||
        event.logicalKey == LogicalKeyboardKey.gameButtonA;

    if (!isSelectKey) {
      return;
    }

    if (event is KeyDownEvent && _openSettingsTimer == null) {
      _openSettingsTimer = Timer(const Duration(seconds: 2), _openSettings);
    } else if (event is KeyUpEvent) {
      _openSettingsTimer?.cancel();
      _openSettingsTimer = null;
    }
  }

  void _openSettings() {
    if (!mounted || _settingsOpening) {
      return;
    }

    _settingsOpening = true;
    _openSettingsTimer?.cancel();
    _openSettingsTimer = null;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => UrlInputPage(currentUrl: widget.url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: KeyboardListener(
          focusNode: _remoteFocusNode,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: _openSettings,
            child: Stack(
              children: <Widget>[
                Positioned.fill(child: WebViewWidget(controller: _controller)),
                if (_loadingProgress < 100)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      value: _loadingProgress / 100,
                      minHeight: 3.h,
                      backgroundColor: Colors.transparent,
                      color: const Color(0xFF2DD4BF),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
