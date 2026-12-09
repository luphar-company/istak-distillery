import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../data/catalog.dart';
import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'age_gate.dart';
import 'order_done.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController(text: '+374 ');
  final _address = TextEditingController();
  final _note = TextEditingController();
  final _scroll = ScrollController();
  bool _delivery = true;
  String _payment = 'cash';
  bool _adult = false;
  bool _busy = false;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _phone, _address]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _note]) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  bool get _nameOk => _name.text.trim().length >= 2;
  bool get _phoneOk => _phone.text.replaceAll(RegExp(r'\D'), '').length >= 8;
  bool get _addressOk => !_delivery || _address.text.trim().length >= 5;
  bool get _valid => _nameOk && _phoneOk && _addressOk && _adult;

  Future<void> _place() async {
    setState(() => _tried = true);
    thud();
    if (!_valid) {
      // Bring the first problem into view; the age error sits next to the button already.
      if (!_nameOk || !_phoneOk || !_addressOk) {
        _scroll.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() => _busy = true);
    final order = await StoreScope.read(context).placeOrder(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      delivery: _delivery,
      address: _address.text.trim(),
      payment: _payment == 'cash' ? 'Cash on ${_delivery ? 'delivery' : 'pickup'}' : 'Card on ${_delivery ? 'delivery' : 'pickup'}',
      note: _note.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => OrderDoneScreen(order: order),
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final mq = MediaQuery.of(context);
    String? err(bool ok, String msg) => _tried && !ok ? msg : null;

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: CustomScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                PageHeader(
                  title: 'Checkout',
                  eyebrow: 'Your details',
                  leading: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Icon(CupertinoIcons.arrow_left, color: C.ink, size: 22),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 8, 24, 130 + mq.padding.bottom),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Step('01', 'How would you like it?'),
                        UnderlineTabs<bool>(
                          items: const {true: 'Delivery', false: 'Pickup'},
                          value: _delivery,
                          onChanged: (v) => setState(() => _delivery = v),
                        ),
                        const SizedBox(height: 40),
                        const _Step('02', 'Contact'),
                        _Field(controller: _name, label: 'Full name', error: err(_nameOk, 'Please enter your name'),
                            hints: const [AutofillHints.name], caps: TextCapitalization.words),
                        _Field(controller: _phone, label: 'Phone', error: err(_phoneOk, 'Please enter a valid phone number'),
                            hints: const [AutofillHints.telephoneNumber], keyboard: TextInputType.phone),
                        const SizedBox(height: 28),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: _delivery
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _Step('03', 'Delivery address'),
                                    _Field(
                                      controller: _address,
                                      label: 'Street, building, apartment, city',
                                      error: err(_addressOk, 'Please enter a delivery address'),
                                      hints: const [AutofillHints.fullStreetAddress],
                                      lines: 2,
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const _Step('03', 'Pickup from'),
                                    Container(height: 0.6, color: C.hair),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('ISTAK DISTILLERY', style: T.h2.copyWith(fontSize: 17)),
                                          const SizedBox(height: 4),
                                          Text(Catalog.address, style: T.body.copyWith(fontSize: 15)),
                                        ],
                                      ),
                                    ),
                                    Container(height: 0.6, color: C.hair),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 40),
                        const _Step('04', 'Payment on receipt'),
                        Row(
                          children: [
                            Expanded(
                                child: _Option(
                                    label: 'Cash', icon: CupertinoIcons.money_dollar, selected: _payment == 'cash', onTap: () => setState(() => _payment = 'cash'))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _Option(
                                    label: 'Card', icon: CupertinoIcons.creditcard, selected: _payment == 'card', onTap: () => setState(() => _payment = 'card'))),
                          ],
                        ),
                        const SizedBox(height: 26),
                        _Field(controller: _note, label: 'Note — gift message, instructions (optional)', lines: 2),
                        const SizedBox(height: 44),
                        const _Step('05', 'Your order'),
                        Container(height: 0.6, color: C.hair),
                        for (final l in store.lines)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 54,
                                  decoration: BoxDecoration(
                                      color: l.product.darkStage ? C.night : l.product.tint, borderRadius: BorderRadius.circular(3)),
                                  padding: const EdgeInsets.all(4),
                                  child: Image.asset(l.product.image, fit: BoxFit.contain),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(l.product.name.toUpperCase(), style: T.h2.copyWith(fontSize: 15)),
                                      Text('${l.size.label} × ${l.qty}', style: T.small),
                                    ],
                                  ),
                                ),
                                Text(amd(l.total), style: T.price.copyWith(fontSize: 15)),
                              ],
                            ),
                          ),
                        Container(height: 0.6, color: C.hair),
                        Row2('Delivery', _delivery ? 'Confirmed by phone' : 'Free'),
                        Container(height: 0.6, color: C.hair),
                        Row2('TOTAL', amd(store.subtotal), strong: true),
                        Container(height: 0.6, color: C.hair),
                        const SizedBox(height: 26),
                        CheckRow(
                          value: _adult,
                          onChanged: (v) => setState(() => _adult = v),
                          child: Text('I confirm I am $legalAge years of age or older.', style: T.body.copyWith(color: C.ink, fontSize: 15)),
                        ),
                        _Error(err(_adult, 'Please confirm your age to place the order')),
                        const SizedBox(height: 8),
                        Text('ID may be requested on delivery or pickup. Please enjoy responsibly.', style: T.small),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, mq.padding.bottom > 0 ? mq.padding.bottom : 12),
                  decoration: const BoxDecoration(
                    color: Color(0xD9F2F0EB),
                    border: Border(top: BorderSide(color: C.hair, width: 0.6)),
                  ),
                  child: PrimaryButton(
                    label: 'Place order',
                    trailing: amd(store.subtotal),
                    busy: _busy,
                    onPressed: store.lines.isEmpty ? null : _place,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.n, this.title);
  final String n;
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(n, style: T.eyebrow.copyWith(fontSize: 11)),
            const SizedBox(width: 12),
            Expanded(child: Text(title.toUpperCase(), style: T.h2.copyWith(fontSize: 19, letterSpacing: 0.8))),
          ],
        ),
      );
}

/// Underlined text field with a small label above.
class _Field extends StatefulWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.error,
    this.hints,
    this.keyboard,
    this.caps = TextCapitalization.none,
    this.lines = 1,
  });
  final TextEditingController controller;
  final String label;
  final String? error;
  final List<String>? hints;
  final TextInputType? keyboard;
  final TextCapitalization caps;
  final int lines;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = _focus.hasFocus;
    final hasError = widget.error != null;
    final line = hasError ? const Color(0xFFB3261E) : (active ? C.ink : C.hair);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label.toUpperCase(),
              style: T.eyebrow.copyWith(fontSize: 9.5, letterSpacing: 1.6, color: active ? C.copper : C.muted)),
          CupertinoTextField(
            controller: widget.controller,
            focusNode: _focus,
            autofillHints: widget.hints,
            keyboardType: widget.lines > 1 ? TextInputType.multiline : widget.keyboard,
            textCapitalization: widget.caps,
            minLines: 1,
            maxLines: widget.lines,
            cursorColor: C.copper,
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
            style: T.body.copyWith(color: C.ink, fontSize: 17),
            decoration: const BoxDecoration(),
          ),
          AnimatedContainer(duration: const Duration(milliseconds: 220), height: active || hasError ? 1.2 : 0.6, color: line),
          _Error(widget.error),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.text);
  final String? text;
  @override
  Widget build(BuildContext context) => AnimatedSize(
        duration: const Duration(milliseconds: 220),
        child: text == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(text!, style: T.small.copyWith(color: const Color(0xFFB3261E), fontSize: 12.5)),
              ),
      );
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        tap();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? C.ink : const Color(0x00000000),
          border: Border.all(color: selected ? C.ink : C.hair, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: selected ? CupertinoColors.white : C.ink2),
            const SizedBox(width: 12),
            Text(label.toUpperCase(), style: T.label.copyWith(fontSize: 12.5, color: selected ? CupertinoColors.white : C.ink)),
          ],
        ),
      ),
    );
  }
}
