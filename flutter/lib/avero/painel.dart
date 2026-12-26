// Avero Ajuda: modified version of RustDesk, added by Innova Flow on 2026-12-26. AGPL-3.0.
// The only screen the church sees: call for help, talk, and end. Text from the other side is
// shown as plain text, never as a link or an instruction for the program.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';
import 'package:window_size/window_size.dart' as window_size;

const averoSize = Size(420, 600), averoBar = Size(420, 72);
const _server = String.fromEnvironment('AVERO_CHAT');
const _test = bool.fromEnvironment('AVERO_TEST');

// Avero's own colors, from the chat already used in the app (AveroChatWidget.tsx).
const _deep = Color(0xFF040810), _navy = Color(0xFF0F1520), _paper = Color(0xFFFAFBFC), _blue = Color(0xFF1580B0);
const _mine = Color(0xFFD9EEF8), _line = Color(0xFFD5DCE5), _gray = Color(0xFF4B5563), _sky = Color(0xFF7DD3FC), _red = Color(0xFFC62828);

const _t = {
  'pt': {
    'who': 'Aline, da Avero Audio',
    'typing': 'digitando',
    'new': 'mensagem nova',
    'news': 'mensagens novas',
    'q1': 'Já liguei o cabo',
    'q2': 'Não achei',
    'q3': 'Está saindo som',
    'cardT': 'Posso ver a sua tela?',
    'cardB': 'Vou ver a tela e mexer no mouse para arrumar o som. Você acompanha tudo e encerra quando quiser.',
    'no': 'Agora não',
    'allowed': 'Você autorizou. A Aline está vendo a sua tela.',
    'ended1': 'A Aline não está mais vendo a sua tela.',
    'mini': 'Recolher',
    'big': 'Abrir a conversa',
    'hello': 'Precisa de ajuda com o Avero?',
    'name': 'Seu nome',
    'church': 'Nome da igreja',
    'call': 'Chamar a Aline',
    'wait': 'Preparando',
    'called': 'Aline foi chamada',
    'none': 'Conversando com você',
    'asking': 'Esperando você autorizar',
    'on': 'A Aline está vendo a sua tela',
    'off': 'Sem internet. Tentando de novo.',
    'end': 'Encerrar',
    'write': 'Escreva aqui',
    'send': 'Enviar',
    'pass': 'Nunca escreva senha aqui.',
    'first': 'Recebemos seu chamado. Já vamos falar com você por aqui.',
    'many': 'Muitas chamadas seguidas. Espere 10 minutos.',
    'fields': 'Escreva seu nome e o nome da igreja.',
    'fail': 'Não consegui ligar. Confira a internet e tente de novo.',
    'ended': 'A ajuda acabou. Pode fechar o programa.',
    'voice': 'Ler em voz alta',
    'air': 'Voz desligada durante a transmissão',
    'promise': 'Ela só vê a tela se você clicar em Aceitar. Fechar o programa encerra tudo.',
    'mac': 'O Mac pede sua permissão',
    'mac1': '1. Gravação de Tela',
    'mac2': '2. Acessibilidade',
    'open': 'Abrir',
    'me': 'Você',
    'accept': 'Aceitar',
    'close': 'Fechar',
  },
  'en': {
    'who': 'Aline, from Avero Audio',
    'typing': 'typing',
    'new': 'new message',
    'news': 'new messages',
    'q1': 'I connected the cable',
    'q2': 'I cannot find it',
    'q3': 'There is sound now',
    'cardT': 'May I see your screen?',
    'cardB': 'I will see the screen and use the mouse to fix the sound. You can watch everything and end it at any time.',
    'no': 'Not now',
    'allowed': 'You allowed it. Aline is seeing your screen.',
    'ended1': 'Aline is no longer seeing your screen.',
    'mini': 'Collapse',
    'big': 'Open the chat',
    'hello': 'Need help with Avero?',
    'name': 'Your name',
    'church': 'Church name',
    'call': 'Call Aline',
    'wait': 'Getting ready',
    'called': 'Aline has been called',
    'none': 'Chatting with you',
    'asking': 'Waiting for your permission',
    'on': 'Aline is seeing your screen',
    'off': 'No internet. Trying again.',
    'end': 'End',
    'write': 'Write here',
    'send': 'Send',
    'pass': 'Never write a password here.',
    'first': 'We got your call. We will talk to you here shortly.',
    'many': 'Too many calls in a row. Wait 10 minutes.',
    'fields': 'Write your name and the church name.',
    'fail': 'Could not connect. Check the internet and try again.',
    'ended': 'The help has ended. You can close the program.',
    'voice': 'Read out loud',
    'air': 'Voice is off while you are live',
    'promise': 'She only sees the screen if you click Accept. Closing the program ends everything.',
    'mac': 'The Mac needs your permission',
    'mac1': '1. Screen Recording',
    'mac2': '2. Accessibility',
    'open': 'Open',
    'me': 'You',
    'accept': 'Accept',
    'close': 'Close',
  },
  'es': {
    'who': 'Aline, de Avero Audio',
    'typing': 'escribiendo',
    'new': 'mensaje nuevo',
    'news': 'mensajes nuevos',
    'q1': 'Ya conecté el cable',
    'q2': 'No lo encontré',
    'q3': 'Ya sale sonido',
    'cardT': '¿Puedo ver su pantalla?',
    'cardB': 'Voy a ver la pantalla y usar el mouse para arreglar el sonido. Usted ve todo y termina cuando quiera.',
    'no': 'Ahora no',
    'allowed': 'Usted autorizó. Aline está viendo su pantalla.',
    'ended1': 'Aline ya no está viendo su pantalla.',
    'mini': 'Minimizar',
    'big': 'Abrir el chat',
    'hello': '¿Necesita ayuda con Avero?',
    'name': 'Su nombre',
    'church': 'Nombre de la iglesia',
    'call': 'Llamar a Aline',
    'wait': 'Preparando',
    'called': 'Aline fue llamada',
    'none': 'Conversando con usted',
    'asking': 'Esperando su permiso',
    'on': 'Aline está viendo su pantalla',
    'off': 'Sin internet. Intentando de nuevo.',
    'end': 'Terminar',
    'write': 'Escriba aquí',
    'send': 'Enviar',
    'pass': 'Nunca escriba contraseñas aquí.',
    'first': 'Recibimos su llamada. En breve le hablamos por aquí.',
    'many': 'Muchas llamadas seguidas. Espere 10 minutos.',
    'fields': 'Escriba su nombre y el nombre de la iglesia.',
    'fail': 'No pude conectar. Revise internet e intente de nuevo.',
    'ended': 'La ayuda terminó. Puede cerrar el programa.',
    'voice': 'Leer en voz alta',
    'air': 'Voz apagada durante la transmisión',
    'promise': 'Ella solo ve la pantalla si usted hace clic en Aceptar. Cerrar el programa termina todo.',
    'mac': 'La Mac pide su permiso',
    'mac1': '1. Grabación de pantalla',
    'mac2': '2. Accesibilidad',
    'open': 'Abrir',
    'me': 'Usted',
    'accept': 'Aceptar',
    'close': 'Cerrar',
  },
};

String averoLang() {
  final l = Platform.localeName.split(RegExp('[_.-]')).first.toLowerCase();
  return _t.containsKey(l) ? l : (l == 'c' ? 'pt' : 'en');
}

String averoText(String key, [String? lang]) => _t[lang ?? averoLang()]![key]!;

/// Bottom right, always on top, and never taller than the screen (Windows at 125% or 150%).
Future<void> averoPlace({bool small = false}) async {
  var size = small ? averoBar : averoSize;
  try {
    final scr = await window_size.getCurrentScreen();
    if (scr != null) {
      final k = isWindows ? scr.scaleFactor : 1.0;
      size = Size(size.width.clamp(280, scr.visibleFrame.width / k - 16).toDouble(), size.height.clamp(64, scr.visibleFrame.height / k - 16).toDouble());
    }
  } catch (_) {}
  await windowManager.setResizable(true);
  await windowManager.setMinimumSize(const Size(280, 64));
  await windowManager.setAlwaysOnTop(true);
  await windowManager.setSizeAlignment(size, Alignment.bottomRight);
}

class AveroPainel extends StatefulWidget {
  const AveroPainel({Key? key}) : super(key: key);
  @override
  State<AveroPainel> createState() => _AveroPainelState();
}

class _AveroPainelState extends State<AveroPainel> with WindowListener {
  final _name = TextEditingController(), _church = TextEditingController(), _text = TextEditingController();
  final _scroll = ScrollController(), _focus = FocusNode();
  final _msgs = <Map<String, dynamic>>[];
  var _lang = averoLang(), _desk = '', _error = '', _key = '';
  var _called = false, _online = false, _over = false, _voice = false, _onAir = false, _busy = false, _small = false, _typing = false;
  var _ready = false; // Accept only works a moment after it shows: a double click meant for something else is not a yes
  int? _ask, _live; // connection waiting for the person's answer, and the one that is on
  var _unread = 0, _lastTyping = 0;
  WebSocket? _ws;
  Timer? _tick, _typingOff;
  Process? _speaking;

  String s(String k) => averoText(k, _lang);

  /// The download link puts a one-time invite in the file name (AveroAjuda_<invite>.exe or
  /// "Avero Ajuda-<invite>.app"). With it the program calls by itself: nothing to type.
  /// It opens nothing by itself: the screen is only seen after the person clicks Accept.
  static String _findInvite() {
    final names = [Platform.environment['RUSTDESK_APPNAME'] ?? '', Platform.resolvedExecutable];
    for (final n in names) {
      final m = RegExp(r'Ajuda[_-]([a-km-np-z2-9]{12})(?![a-z0-9])').firstMatch(n);
      if (m != null) return m.group(1)!;
    }
    return '';
  }
  var _invite = _findInvite();

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) async {
      final id = (await bind.mainGetMyId()).replaceAll(' ', '');
      if (mounted && (id != _desk || isMacOS)) setState(() => _desk = id);
      if (mounted && _invite.isNotEmpty && !_called && !_busy && _desk.isNotEmpty && _error.isEmpty) _connect();
    });
    // This window is also the one that answers "may I come in?". No second window, no second program.
    bind.startGlobalEventStream(appType: 'cm').listen(_connection);
    bind.cmInit();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _tick?.cancel();
    _ws?.close();
    super.dispose();
  }

  @override
  void onWindowClose() => _end();

  void _toggle(bool small) {
    setState(() { _small = small; if (!small) _unread = 0; });
    averoPlace(small: small);
    if (!small) _down();
  }

  // ---- control of the computer ----
  void _connection(String raw) {
    if (!mounted) return;
    final e = jsonDecode(raw) as Map<String, dynamic>;
    if (e['name'] == 'add_connection') {
      final c = jsonDecode(e['client']) as Map<String, dynamic>, id = c['id'] as int;
      // Only the screen. Files, camera, terminal and tunnels are never offered to the person.
      if (c['is_file_transfer'] == true || c['is_view_camera'] == true || c['is_terminal'] == true || '${c['port_forward'] ?? ''}'.isNotEmpty || (_live != null && _live != id)) {
        bind.cmCloseConnection(connId: id);
        return;
      }
      setState(() {
        if (c['authorized'] == true) {
          _ask = null;
          _live = id;
          _note('allowed');
        } else {
          if (_ask != null && _ask != id) bind.cmCloseConnection(connId: _ask!);
          _ask = id;
          _ready = false;
          Future.delayed(const Duration(milliseconds: 1200), () { if (mounted) setState(() => _ready = true); });
        }
      });
      if (_ask != null) _toggle(false);
      _down();
    } else if (e['name'] == 'on_client_remove') {
      final id = int.tryParse('${e['id']}');
      setState(() {
        if (id == _ask) _ask = null;
        if (id == _live) { _live = null; _note('ended1'); }
      });
      _down();
    }
  }

  void _note(String k) => _msgs.add({'who': 'aviso', 'text': k, 'at': DateTime.now().millisecondsSinceEpoch});

  /// The click must come from the person's own mouse. A click sent from the other side does not count.
  Future<void> _answer(bool yes) async {
    final id = _ask;
    if (id == null) return;
    if (!yes) { bind.cmCloseConnection(connId: id); setState(() => _ask = null); return; }
    final at = DateTime.now().millisecondsSinceEpoch;
    await bind.cmCheckClickTime(connId: id);
    await Future.delayed(const Duration(milliseconds: 120));
    if (at - await bind.cmGetClickTime() <= 120 || !mounted || _ask != id) return;
    bind.cmLoginRes(connId: id, res: true);
    setState(() { _ask = null; _live = id; _note('allowed'); });
    _down();
  }

  // ---- conversation ----
  Future<void> _connect() async {
    final u = Uri.tryParse(_server);
    if (u == null || !(u.scheme == 'wss' || (_test && u.scheme == 'ws'))) return _fail('fail');
    setState(() { _busy = true; _error = ''; });
    try {
      final ws = await WebSocket.connect(_server).timeout(const Duration(seconds: 10));
      ws.pingInterval = const Duration(seconds: 20);
      _ws = ws;
      ws.listen(_receive, onDone: () => _lost(ws), onError: (_) => _lost(ws), cancelOnError: true);
      _send(_key.isEmpty && _invite.isNotEmpty
          ? {'t': 'call', 'invite': _invite, 'lang': _lang, 'desk': _desk, 'platform': Platform.operatingSystem}
          : _key.isEmpty
          ? {'t': 'call', 'name': _name.text, 'church': _church.text, 'lang': _lang, 'desk': _desk, 'platform': Platform.operatingSystem}
          : {'t': 'resume', 'key': _key});
    } catch (_) {
      _called ? _again() : _fail('fail');
    }
  }

  void _fail(String e) { if (mounted) setState(() { _busy = false; _error = e; }); }
  void _send(Map<String, dynamic> m) => _ws?.add(jsonEncode(m));
  void _again() => Future.delayed(const Duration(seconds: 3), () { if (mounted && !_over) _connect(); });
  void _lost(WebSocket ws) {
    if (!mounted || ws != _ws) return;
    setState(() { _online = false; _busy = false; });
    if (_called && !_over) _again();
  }

  void _down() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
      });

  Future<void> _receive(dynamic raw) async {
    if (raw is! String || !mounted) return;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    switch (m['t']) {
      case 'ok':
        final notes = _msgs.where((x) => x['who'] == 'aviso').toList();
        setState(() {
          _key = m['key'];
          if (m['name'] is String) _name.text = m['name'];
          if (m['church'] is String) _church.text = m['church'];
          _called = _online = true;
          _busy = false;
          _msgs..clear()..addAll((m['msgs'] as List).cast<Map<String, dynamic>>())..addAll(notes)..sort((a, b) => (a['at'] as int).compareTo(b['at'] as int));
        });
        break;
      case 'msg':
        final team = m['who'] == 'equipe';
        setState(() { _msgs.add(m); if (team) { _typing = false; if (_small) _unread++; } });
        if (team) _say(m['text']);
        break;
      case 'typing':
        _typingOff?.cancel();
        _typingOff = Timer(const Duration(seconds: 5), () { if (mounted) setState(() => _typing = false); });
        setState(() => _typing = true);
        break;
      case 'state':
        setState(() => _onAir = m['onAir'] == true);
        if (_onAir) _speaking?.kill();
        return;
      case 'need_code':
        // Goes straight to whoever asked. It is not a message and is never shown here.
        _send({'t': 'code', 'code': (await bind.mainGetTemporaryPassword()).trim()});
        return;
      case 'error':
        if (m['error'] == 'invite') { _invite = ''; _ws?.close(); setState(() { _busy = false; }); }
        else if (m['error'] == 'ended') { setState(() => _over = true); } else { _fail(m['error'] == 'many' ? 'many' : 'fields'); }
        break;
      case 'end':
        if (_live != null) bind.cmCloseConnection(connId: _live!);
        if (_ask != null) bind.cmCloseConnection(connId: _ask!);
        setState(() => _over = true);
        break;
    }
    _down();
  }

  /// The voice that comes with the computer. The text goes in by stdin, never in the command.
  Future<void> _say(String text) async {
    if (!_voice || _onAir) return;
    _speaking?.kill();
    try {
      final p = _speaking = isWindows
          ? await Process.start('powershell', ['-NoProfile', '-NonInteractive', '-Command',
              r'[Console]::InputEncoding=[Text.Encoding]::UTF8;Add-Type -AssemblyName System.Speech;$s=New-Object System.Speech.Synthesis.SpeechSynthesizer;$s.Speak([Console]::In.ReadToEnd())'])
          : await Process.start(isMacOS ? 'say' : 'spd-say', isMacOS ? ['-f', '-'] : ['-e']);
      p.stdin.add(utf8.encode(text));
      await p.stdin.close();
    } catch (_) {/* no voice on this computer: the text is on the screen */}
  }

  void _write([String? quick]) {
    final t = (quick ?? _text.text).trim();
    if (t.isEmpty || !_online || _over) return;
    _send({'t': 'msg', 'text': t});
    if (quick == null) _text.clear();
    _focus.requestFocus();
  }

  void _writing(String _) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastTyping > 3000 && _online) { _lastTyping = now; _send({'t': 'typing'}); }
  }

  /// Ends everything: the conversation, the control and the program.
  Future<void> _end() async {
    try {
      if (_live != null) await bind.cmCloseConnection(connId: _live!);
      _send({'t': 'bye'});
      await _ws?.close().timeout(const Duration(seconds: 1));
    } catch (_) {} finally {
      exit(0);
    }
  }

  // ---- screen ----
  @override
  Widget build(BuildContext context) => Material(
      color: _paper,
      child: DefaultTextStyle(
          style: const TextStyle(color: _navy, fontSize: 17, height: 1.35),
          child: LayoutBuilder(builder: (_, box) => _small || box.maxHeight < 130 ? _head(true) : Column(children: [
                _head(false),
                Expanded(child: _called ? _chat(box.maxHeight < 480) : _form()),
              ]))));

  String get _status => !_called ? '' : _over ? s('ended') : !_online ? s('off') : _live != null ? s('on') : _ask != null ? s('asking') : _msgs.any((m) => m['who'] == 'equipe') ? s('none') : s('called');

  Widget _face(double d) => Container(
      width: d, height: d,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _live != null ? _sky : Colors.white24, width: 2), image: const DecorationImage(image: AssetImage('assets/aline.png'), fit: BoxFit.cover)));

  Widget _head(bool bar) {
    final news = _unread == 0 ? '' : '$_unread ${s(_unread == 1 ? 'new' : 'news')}';
    return GestureDetector(
        onPanStart: (_) => windowManager.startDragging(),
        child: Container(
            color: _live != null ? _blue : _deep,
            height: bar ? double.infinity : null,
            padding: EdgeInsets.fromLTRB(12, bar ? 7 : 10, 10, bar ? 7 : 10),
            child: _called || bar
                ? Row(children: [
                    _face(46),
                    const SizedBox(width: 10),
                    Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(bar ? 'Aline' : s('who'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, height: 1.2)),
                      Text(bar && news.isNotEmpty ? news : _status, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: 14, height: 1.2, fontWeight: news.isNotEmpty || _live != null ? FontWeight.w700 : FontWeight.w400)),
                    ])),
                    IconButton(tooltip: s(_small ? 'big' : 'mini'), iconSize: 30, color: Colors.white, onPressed: () => _toggle(!_small), icon: Icon(_small ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded)),
                    _button(s(_over ? 'close' : 'end'), _end, _red),
                  ])
                : Row(children: [
                    Image.asset('assets/avero-logo.png', height: 30),
                    const Spacer(),
                    IconButton(tooltip: s('close'), iconSize: 26, color: Colors.white, onPressed: _end, icon: const Icon(Icons.close_rounded)),
                  ])));
  }

  Widget _button(String t, VoidCallback? f, Color c, {Color ink = Colors.white, double h = 44}) => ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: ink, disabledBackgroundColor: const Color(0xFFE5E9EF), disabledForegroundColor: _gray, elevation: 0,
          minimumSize: Size(44, h), padding: const EdgeInsets.symmetric(horizontal: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: ink == Colors.white ? BorderSide.none : const BorderSide(color: _line)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      onPressed: f, child: Text(t, textAlign: TextAlign.center));

  Widget _field(TextEditingController c, String label, int max, {FocusNode? focus, VoidCallback? go, VoidCallback? enter, ValueChanged<String>? change}) => TextField(
      controller: c, focusNode: focus, maxLength: max, onSubmitted: (_) => (go ?? enter)?.call(), onChanged: change,
      style: const TextStyle(color: _navy, fontSize: 18), cursorColor: _blue, contextMenuBuilder: null,
      inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
      decoration: InputDecoration(
          labelText: go == null ? label : null, hintText: go == null ? null : label, labelStyle: const TextStyle(color: _gray, fontSize: 16), hintStyle: const TextStyle(color: _gray, fontSize: 18),
          counterText: '', filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), isDense: true,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF7B8794))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _blue, width: 2))));

  Widget _form() {
    final ready = RegExp(r'^\d{6,12}$').hasMatch(_desk);
    void call() { if (ready && !_busy) _name.text.trim().length < 2 || _church.text.trim().length < 2 ? _fail('fields') : _connect(); }
    return SingleChildScrollView(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [_face(72), const SizedBox(width: 14), Expanded(child: Text(s('hello'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)))]),
      const SizedBox(height: 18),
      _field(_name, s('name'), 60),
      const SizedBox(height: 12),
      _field(_church, s('church'), 80, enter: call),
      const SizedBox(height: 14),
      SizedBox(height: 54, child: _button(s(ready && !_busy ? 'call' : 'wait'), ready && !_busy ? call : null, _blue)),
      if (_error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(s(_error), style: const TextStyle(color: _red, fontWeight: FontWeight.w600))),
      const SizedBox(height: 14),
      Text(s('promise'), style: const TextStyle(color: _gray, fontSize: 16)),
      const SizedBox(height: 10),
      Wrap(alignment: WrapAlignment.center, children: [
        for (final l in const {'pt': 'Português', 'en': 'English', 'es': 'Español'}.entries)
          TextButton(onPressed: () => setState(() => _lang = l.key), child: Text(l.value, style: TextStyle(fontSize: 15, color: l.key == _lang ? _navy : _blue, fontWeight: l.key == _lang ? FontWeight.w800 : FontWeight.w500))),
      ]),
    ]));
  }

  Widget _mac() {
    if (!isMacOS) return const SizedBox();
    final screen = bind.mainIsCanScreenRecording(prompt: false), use = bind.mainIsProcessTrusted(prompt: false);
    if (screen && use) return const SizedBox();
    Widget row(String k, bool ok, String pane, void Function() ask) => Row(children: [
          Expanded(child: Text(s(k))),
          ok ? const Icon(Icons.check_rounded, color: _blue) : TextButton(onPressed: () { ask(); launchUrl(Uri.parse('x-apple.systempreferences:com.apple.preference.security?$pane')); }, child: Text(s('open'), style: const TextStyle(fontSize: 16, color: _blue, fontWeight: FontWeight.w700))),
        ]);
    return _card([
      Text(s('mac'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      row('mac1', screen, 'Privacy_ScreenCapture', () => bind.mainIsCanScreenRecording(prompt: true)),
      row('mac2', use, 'Privacy_Accessibility', () => bind.mainIsProcessTrusted(prompt: true)),
    ]);
  }

  Widget _card(List<Widget> c) => Container(
      margin: const EdgeInsets.symmetric(vertical: 6), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: _blue, width: 2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: c));

  String _hour(dynamic at) {
    final d = DateTime.fromMillisecondsSinceEpoch(at as int), h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  Widget _bubble(Map<String, dynamic> m, double wide) {
    final me = m['who'] == 'igreja';
    if (m['who'] == 'aviso')
      return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${s(m['text'])} ${_hour(m['at'])}', textAlign: TextAlign.center, style: const TextStyle(color: _gray, fontSize: 15)));
    const r = Radius.circular(18), k = Radius.circular(5);
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (!me) Padding(padding: const EdgeInsets.only(right: 8), child: _face(30)),
          Flexible(child: Container(
              constraints: BoxConstraints(maxWidth: wide * .78),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              decoration: BoxDecoration(color: me ? _mine : Colors.white, border: Border.all(color: me ? _mine : _line), borderRadius: BorderRadius.only(topLeft: r, topRight: r, bottomLeft: me ? r : k, bottomRight: me ? k : r)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(m['text'], style: const TextStyle(fontSize: 18, height: 1.35)),
                const SizedBox(height: 2),
                Text(_hour(m['at']), style: const TextStyle(fontSize: 13, color: _gray)),
              ]))),
        ]));
  }

  Widget _chat(bool short) => LayoutBuilder(builder: (_, box) => Column(children: [
        Expanded(child: ListView(controller: _scroll, padding: const EdgeInsets.fromLTRB(12, 14, 12, 6), children: [
          if (!_msgs.any((m) => m['who'] == 'equipe')) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(s('first'), textAlign: TextAlign.center, style: const TextStyle(color: _gray, fontSize: 16))),
          _mac(),
          for (final m in _msgs) _bubble(m, box.maxWidth),
          if (_typing) Row(children: [_face(30), const SizedBox(width: 8), _Dots(label: s('typing'))]),
          if (_ask != null)
            _card([
              Text(s('cardT'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 6),
              Text(s('cardB'), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              _button(s('accept'), () { if (_ready) _answer(true); }, _blue, h: 52),
              const SizedBox(height: 8),
              _button(s('no'), () => _answer(false), Colors.white, ink: _navy),
            ]),
        ])),
        if (_ask == null || !short)
          Container(
              decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: _line))),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (!_over && !short) Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final q in ['q1', 'q2', 'q3']) OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: _blue, backgroundColor: Colors.white, minimumSize: const Size(44, 40), side: const BorderSide(color: _blue), shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 12), textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      onPressed: _online ? () => _write(s(q)) : null, child: Text(s(q))),
                ]),
                if (!_over && !short) const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _field(_text, s('write'), 500, focus: _focus, go: _write, change: _writing)),
                  const SizedBox(width: 8),
                  Tooltip(message: s('send'), child: Material(color: _online && !_over ? _blue : _gray, borderRadius: BorderRadius.circular(12), child: InkWell(borderRadius: BorderRadius.circular(12), onTap: _online && !_over ? _write : null, child: const SizedBox(width: 50, height: 48, child: Icon(Icons.send_rounded, color: Colors.white))))),
                ]),
                const SizedBox(height: 4),
                Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(s('pass'), style: const TextStyle(color: _gray, fontSize: 14)),
                  TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: _blue, padding: const EdgeInsets.symmetric(horizontal: 6)),
                      onPressed: _onAir ? null : () => setState(() { _voice = !_voice; if (!_voice) _speaking?.kill(); }),
                      icon: Icon(_voice && !_onAir ? Icons.volume_up_rounded : Icons.volume_off_rounded, size: 20), label: Text(s(_onAir ? 'air' : 'voice'), style: const TextStyle(fontSize: 14))),
                ]),
              ])),
      ]));
}

/// Three dots that rise in turn while Aline is typing.
class _Dots extends StatefulWidget {
  final String label;
  const _Dots({required this.label});
  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _line), borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(widget.label, style: const TextStyle(color: _gray, fontSize: 16)),
        const SizedBox(width: 6),
        AnimatedBuilder(animation: _c, builder: (_, __) => Row(children: [
              for (var i = 0; i < 3; i++) Transform.translate(offset: Offset(0, -4 * (1 - ((_c.value * 3 - i).clamp(0, 1) * 2 - 1).abs()).toDouble()), child: Container(width: 6, height: 6, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: const BoxDecoration(color: _blue, shape: BoxShape.circle))),
            ])),
      ]));
}
