import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import '../widgets/thiruvila_logo.dart';

/// Registration & Login screen with persistent household auth and instant demo access.
class AuthScreen extends StatefulWidget {
  final AppState appState;
  const AuthScreen({super.key, required this.appState});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _loadSampleData = true;
  bool _submitting = false;
  String? _errorText;

  final _nameCtrl = TextEditingController();
  final _familyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _familyCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final String? err;
    if (_isRegister) {
      err = await widget.appState.register(
        name: _nameCtrl.text,
        familyName: _familyCtrl.text,
        email: _emailCtrl.text,
        password: _passCtrl.text,
        loadSampleData: _loadSampleData,
      );
    } else {
      err = await widget.appState.login(
        email: _emailCtrl.text,
        password: _passCtrl.text,
      );
    }

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorText = err;
    });
  }

  Future<void> _demoLogin() async {
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    final err = await widget.appState.loginDemo();
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorText = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 860;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: ThiruvilaColors.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 960 : 460),
                child: isWide
                    ? Row(
                        children: [
                          const Expanded(child: _WelcomeShowcase()),
                          const SizedBox(width: 28),
                          Expanded(child: _buildFormCard(context)),
                        ],
                      )
                    : Column(
                        children: [
                          const ThiruvilaLogo(size: 74),
                          const SizedBox(height: 12),
                          const Text(
                            'THIRUVILA',
                            style: TextStyle(
                              color: ThiruvilaColors.goldBright,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Festival & Family Function Planner',
                            style: TextStyle(color: Color(0xFFF6E3CE), fontSize: 13.5),
                          ),
                          const SizedBox(height: 22),
                          _buildFormCard(context),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThiruvilaColors.ivory,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ThiruvilaColors.gold.withValues(alpha: 0.45), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ThoranamBorder(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _isRegister ? 'Create Household Account' : 'Welcome Back',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ThiruvilaColors.maroonDeep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isRegister
                        ? 'Plan festivals & family functions together without stress.'
                        : 'Sign in to view your festivals, tasks & budgets.',
                    style: const TextStyle(fontSize: 13, color: ThiruvilaColors.inkMuted),
                  ),
                  const SizedBox(height: 16),

                  // Toggle Login / Register
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ThiruvilaColors.sandalwood,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeTab(
                            label: 'Login',
                            selected: !_isRegister,
                            onTap: () => setState(() {
                              _isRegister = false;
                              _errorText = null;
                            }),
                          ),
                        ),
                        Expanded(
                          child: _ModeTab(
                            label: 'Register',
                            selected: _isRegister,
                            onTap: () => setState(() {
                              _isRegister = true;
                              _errorText = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_errorText != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: ThiruvilaColors.crimsonSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ThiruvilaColors.crimson.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, size: 18, color: ThiruvilaColors.crimson),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorText!,
                              style: const TextStyle(
                                color: ThiruvilaColors.crimson,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (_isRegister) ...[
                    TextFormField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: ThiruvilaColors.ink),
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _familyCtrl,
                      style: const TextStyle(color: ThiruvilaColors.ink),
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Family / Household Name',
                        hintText: 'e.g., Sundaram Family',
                        prefixIcon: Icon(Icons.family_restroom_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  TextFormField(
                    controller: _emailCtrl,
                    style: const TextStyle(color: ThiruvilaColors.ink),
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || !v.contains('@') || !v.contains('.')) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtrl,
                    style: const TextStyle(color: ThiruvilaColors.ink),
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Password must be at least 6 characters'
                        : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),

                  if (_isRegister) ...[
                    const SizedBox(height: 6),
                    CheckboxListTile(
                      value: _loadSampleData,
                      onChanged: (v) => setState(() => _loadSampleData = v ?? true),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: ThiruvilaColors.maroon,
                      title: const Text(
                        'Include sample Pongal & Housewarming plan',
                        style: TextStyle(fontSize: 12.5, color: ThiruvilaColors.inkMuted),
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ThiruvilaColors.maroon,
                        foregroundColor: Colors.white,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isRegister ? 'Create Account & Enter' : 'Login to THIRUVILA'),
                    ),
                  ),

                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: ThiruvilaColors.borderLight)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ThiruvilaColors.inkFaint,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: ThiruvilaColors.borderLight)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: _submitting ? null : _demoLogin,
                    icon: const Icon(Icons.auto_awesome_rounded, color: ThiruvilaColors.orange),
                    label: const Text('Explore Demo Family Account'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ThiruvilaColors.maroon,
                      side: const BorderSide(color: ThiruvilaColors.gold, width: 1.4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Demo: family@thiruvila.in  •  thiruvila123',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: ThiruvilaColors.inkFaint),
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

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? ThiruvilaColors.maroon : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : ThiruvilaColors.inkMuted,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

class _WelcomeShowcase extends StatelessWidget {
  const _WelcomeShowcase();

  @override
  Widget build(BuildContext context) {
    final highlights = [
      (Icons.celebration_rounded, 'Festivals & Functions', 'Pongal, Diwali, Weddings, Grihapravesam & more'),
      (Icons.checklist_rounded, '7-Category Checklists', 'From house cleaning & sweets to traditional rituals'),
      (Icons.family_restroom_rounded, 'Family Assignments', 'Assign tasks, track progress & get completion alerts'),
      (Icons.pie_chart_rounded, 'Budget & Shopping', 'Visual expense charts & smart shopping lists'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ThiruvilaBrandHeader(logoSize: 56, showTagline: true),
          const SizedBox(height: 28),
          const Text(
            'Celebrate every tradition\nwithout last-minute stress.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w800,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bring your entire household together with smart event countdowns, checklists, shopping lists, guest RSVPs, and budget tracking.',
            style: TextStyle(color: Color(0xFFF3DEC8), fontSize: 14.5, height: 1.5),
          ),
          const SizedBox(height: 24),
          ...highlights.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: ThiruvilaColors.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ThiruvilaColors.goldBright.withValues(alpha: 0.35)),
                    ),
                    child: Icon(h.$1, color: ThiruvilaColors.goldBright, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.$2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        Text(
                          h.$3,
                          style: const TextStyle(color: Color(0xFFE7CEB7), fontSize: 12.5),
                        ),
                      ],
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
