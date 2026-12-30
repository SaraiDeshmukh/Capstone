/// The look of ReadFlow in one place: colours, type sizes, and the building
/// blocks every page is made of (cards, buttons, headers, progress bars).
///
/// Made for children aged 5 to 10, so three rules hold everywhere:
///  * text is at least 16 px ([AppText.fine] is for grown-up pages only);
///  * text colours have a contrast of at least 4.5 to 1 on every background;
///  * anything you can tap is at least 48 px high.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../local/dyslexia_settings.dart';

export 'package:flutter/services.dart'
    show TextInputFormatter, FilteringTextInputFormatter;

// ─── Colours ──────────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  // Paper
  static const Color pageBg = Color(0xFFF5EFDD);
  static const Color creamSoft = Color(0xFFEEE4CB);
  static const Color surface = Color(0xFFFCFAF2);

  // Ink: borders, shadows and text
  static const Color ink = Color(0xFF322C21);
  static const Color inkSub = Color(0xFF5F5541);
  static const Color inkMuted = Color(0xFF70644A);

  // The main button colour
  static const Color primary = Color(0xFFAD4720);

  // Bright fills. Text on these is always [ink].
  static const Color sun = Color(0xFFF2C33C);
  static const Color leaf = Color(0xFF6CC48A);
  static const Color sky = Color(0xFF7FBCDD);
  static const Color salmon = Color(0xFFF2909E);
  static const Color lilac = Color(0xFFBBAAF7);
  static const Color orange = Color(0xFFF6A15B);

  // Pale fills. Text on these is [ink], [inkSub] or a matching deep colour.
  static const Color sunLight = Color(0xFFFFF1C2);
  static const Color leafLight = Color(0xFFD9F1E1);
  static const Color skyLight = Color(0xFFDAECF7);
  static const Color salmonLight = Color(0xFFFCE0E5);
  static const Color lilacLight = Color(0xFFE8E1FD);
  static const Color orangeLight = Color(0xFFFDE6D2);

  // Deep colours, dark enough for text and for white labels on top.
  static const Color sunDeep = Color(0xFF855600);
  static const Color leafDeep = Color(0xFF1B7340);
  static const Color skyDeep = Color(0xFF1F6A8F);
  static const Color salmonDeep = Color(0xFFB02B49);
  static const Color lilacDeep = Color(0xFF5B41D6);
  static const Color orangeDeep = Color(0xFFA9400A);

  // Right, not yet, and problems
  static const Color success = leafDeep;
  static const Color successLight = leafLight;
  static const Color notYet = orangeDeep;
  static const Color notYetLight = orangeLight;
  static const Color error = Color(0xFFB5372A);
  static const Color errorLight = Color(0xFFFBE0DC);
}

// ─── Corners and shadows ──────────────────────────────────────────────────────

class AppRadius {
  AppRadius._();
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
  static const double full = 999;
}

/// Flat ink shadows, like a paper cut-out standing off the page.
class AppShadows {
  AppShadows._();
  static const List<BoxShadow> pop = [
    BoxShadow(color: AppColors.ink, offset: Offset(0, 4)),
  ];
  static const List<BoxShadow> popLg = [
    BoxShadow(color: AppColors.ink, offset: Offset(0, 6)),
  ];
}

// ─── Type ─────────────────────────────────────────────────────────────────────

/// Headings are Fraunces and body text is Nunito. With the dyslexia-friendly
/// setting on, everything is Lexend with wider spacing.
class AppText {
  AppText._();

  /// Fetches the letters the app needs, so the first page is not drawn with
  /// others and then jumps. Gives up after [patience]; the letters then appear
  /// as soon as they arrive.
  static Future<void> load({
    Duration patience = const Duration(seconds: 4),
  }) async {
    head(20);
    for (final w in [
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
      FontWeight.w800,
    ]) {
      body(16, w: w);
    }
    try {
      await GoogleFonts.pendingFonts().timeout(patience);
    } catch (e) {
      debugPrint('Fonts: $e');
    }
  }

  static TextStyle head(
    double size, {
    Color color = AppColors.ink,
    FontWeight w = FontWeight.w700,
    double? height,
  }) {
    if (DyslexiaSettings.enabled) {
      return GoogleFonts.lexend(
        fontSize: size,
        fontWeight: w,
        color: color,
        letterSpacing: 0.15,
        height: height ?? 1.3,
      );
    }
    return GoogleFonts.fraunces(
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: -0.015 * size,
      height: height ?? 1.15,
    );
  }

  /// Text for children. Never smaller than 16 px.
  static TextStyle body(
    double size, {
    Color color = AppColors.ink,
    FontWeight w = FontWeight.w500,
    double? height,
  }) => _plain(math.max(size, 16), color, w, height);

  /// Small print for grown-up pages and chart labels. Never smaller than 13 px.
  static TextStyle fine(
    double size, {
    Color color = AppColors.inkSub,
    FontWeight w = FontWeight.w600,
    double? height,
  }) => _plain(math.max(size, 13), color, w, height ?? 1.4);

  static TextStyle _plain(
    double size,
    Color color,
    FontWeight w,
    double? height,
  ) {
    if (DyslexiaSettings.enabled) {
      return GoogleFonts.lexend(
        fontSize: size,
        fontWeight: w == FontWeight.w500 ? FontWeight.w400 : w,
        color: color,
        letterSpacing: 0.4,
        height: height ?? 1.6,
      );
    }
    return GoogleFonts.nunito(
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: 0.1,
      height: height ?? 1.45,
    );
  }

  /// Text to be read as practice: bigger, with more air between the lines.
  static TextStyle passage(double size, {FontWeight w = FontWeight.w600}) {
    if (DyslexiaSettings.enabled) {
      return GoogleFonts.lexend(
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: AppColors.ink,
        letterSpacing: 0.6,
        height: 1.8,
        wordSpacing: 5,
      );
    }
    return GoogleFonts.nunito(
      fontSize: size,
      fontWeight: w,
      color: AppColors.ink,
      letterSpacing: 0.15,
      height: 1.6,
      wordSpacing: 2,
    );
  }
}

// ─── Page layout ──────────────────────────────────────────────────────────────

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x0D322C21);
    for (double x = 0; x < size.width; x += 22) {
      for (double y = 0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => false;
}

/// The cream, dotted paper behind every page.
class DotGridBackground extends StatelessWidget {
  const DotGridBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.pageBg,
    child: CustomPaint(painter: const _DotGridPainter(), child: child),
  );
}

/// Keeps content in a comfortable column instead of stretching it across a
/// laptop screen.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.max = 720});
  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: child,
    ),
  );
}

/// A scrolling page: dotted paper, a centred column and even side margins.
class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.children,
    this.max = 720,
    this.bottomSpace = 40,
    this.topSpace = 20,
    this.controller,
  });
  final List<Widget> children;
  final double max;
  final double topSpace;
  final double bottomSpace;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) => DotGridBackground(
    child: SizedBox.expand(
      child: SingleChildScrollView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(16, topSpace, 16, bottomSpace),
        child: PageWidth(
          max: max,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// A page that fits the screen without scrolling, with its buttons always in
/// view at the bottom. Content that is too tall is drawn a little smaller.
class FitPage extends StatelessWidget {
  const FitPage({
    super.key,
    required this.children,
    required this.buttons,
    this.max = 720,
  });
  final List<Widget> children;
  final List<Widget> buttons;
  final double max;

  Widget _column(List<Widget> children) => PageWidth(
    max: max,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) => DotGridBackground(
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) {
                  final width = box.maxWidth < max ? box.maxWidth : max;
                  final page = SizedBox(width: width, child: _column(children));
                  // A phone on its side is too short to shrink into.
                  return Center(
                    child:
                        box.maxHeight < 260
                            ? SingleChildScrollView(child: page)
                            : FittedBox(fit: BoxFit.scaleDown, child: page),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            _column(buttons),
          ],
        ),
      ),
    ),
  );
}

/// True on a phone, held either way.
bool isPhone(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide < 600;

/// Narrows long lines while the dyslexia-friendly setting is on. The text
/// starts at the top of the page, not in the middle of it.
class DyslexiaReadingWidth extends StatelessWidget {
  const DyslexiaReadingWidth({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Consumer<DyslexiaSettings>(
    builder:
        (_, settings, __) =>
            settings.dyslexiaMode ? PageWidth(max: 560, child: child) : child,
  );
}

// ─── Things you can press ─────────────────────────────────────────────────────

/// Puts the phone's keyboard away, so a message below a text box can be seen.
void closeKeyboard() {
  final focus = FocusManager.instance.primaryFocus;
  final typing =
      focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
  if (typing) focus!.unfocus();
}

/// Adds everything a button needs to any drawing: a press effect, the hand
/// cursor, the keyboard, and a name for screen readers.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.label,
    this.selected,
  });
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed) builder;

  /// Read by screen readers instead of the content.
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _tap() {
    closeKeyboard();
    widget.onTap?.call();
  }

  void _set(bool down) {
    if (mounted && down != _down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: on ? _tap : null,
      child: FocusableActionDetector(
        enabled: on,
        mouseCursor: on ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (f) => setState(() => _focused = f),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _tap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: on ? (_) => _set(true) : null,
          onTapCancel: on ? () => _set(false) : null,
          onTapUp: on ? (_) => _set(false) : null,
          onTap: on ? _tap : null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border:
                  _focused
                      ? Border.all(color: AppColors.lilacDeep, width: 3)
                      : null,
            ),
            child: widget.builder(context, _down),
          ),
        ),
      ),
    );
  }
}

/// A box with an ink outline and a flat shadow. [pressed] pushes it down.
class PopBox extends StatelessWidget {
  const PopBox({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.radius = AppRadius.lg,
    this.padding = const EdgeInsets.all(18),
    this.depth = 4,
    this.pressed = false,
    this.borderColor = AppColors.ink,
    this.borderWidth = 2,
    this.minHeight = 0,
    this.width,
  });
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final double depth;
  final bool pressed;
  final Color borderColor;
  final double borderWidth;
  final double minHeight;
  final double? width;

  @override
  Widget build(BuildContext context) => Padding(
    // Room for the shadow, so boxes never overlap what is below them.
    padding: EdgeInsets.only(bottom: depth),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, pressed ? depth : 0, 0),
      width: width,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          if (depth > 0 && !pressed)
            BoxShadow(color: borderColor, offset: Offset(0, depth)),
        ],
      ),
      child: child,
    ),
  );
}

/// Cards side by side that are all equally wide and equally tall.
///
/// An IntrinsicHeight would do the same with less code, but it keeps measuring
/// text with the old letters when a font arrives late (a bug in Flutter), and
/// then the last line of a card is cut off.
class EqualRow extends MultiChildRenderObjectWidget {
  const EqualRow({super.key, this.gap = 12, required super.children});
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEqualRow(gap);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEqualRow).gap = gap;
}

class _EqualRowData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualRowData> {
  _RenderEqualRow(this._gap);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualRowData) child.parentData = _EqualRowData();
  }

  @override
  void performLayout() {
    if (childCount == 0) {
      size = constraints.smallest;
      return;
    }
    final width = (constraints.maxWidth - _gap * (childCount - 1)) / childCount;
    final cards = getChildrenAsList();
    var height = 0.0;
    for (final card in cards) {
      card.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      height = math.max(height, card.size.height);
    }
    for (final (i, card) in cards.indexed) {
      // Only a lowest height, so that a card can still tell the row when its
      // text grows.
      card.layout(
        BoxConstraints(minWidth: width, maxWidth: width, minHeight: height),
        parentUsesSize: true,
      );
      (card.parentData! as _EqualRowData).offset = Offset(
        i * (width + _gap),
        0,
      );
    }
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A full-width card. Give it [onTap] to make the whole card a button.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.label,
    this.radius = AppRadius.lg,
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final String? label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Widget box(bool pressed) => PopBox(
      color: color,
      padding: padding,
      radius: radius,
      pressed: pressed,
      width: double.infinity,
      child: child,
    );
    if (onTap == null) return box(false);
    return Pressable(onTap: onTap, label: label, builder: (_, p) => box(p));
  }
}

/// The main button. With [onTap] null it is greyed out.
class AppButton extends StatelessWidget {
  const AppButton(
    this.text, {
    super.key,
    required this.onTap,
    this.icon,
    this.color = AppColors.primary,
    this.loading = false,
    this.big = false,
    this.expand = true,
  }) : _outline = false;

  /// The quieter, paper-coloured button.
  const AppButton.outline(
    this.text, {
    super.key,
    required this.onTap,
    this.icon,
    this.big = false,
    this.expand = true,
  }) : color = AppColors.surface,
       loading = false,
       _outline = true;

  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool loading;
  final bool big;
  final bool expand;
  final bool _outline;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null && !loading;
    final dark = ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    final fg =
        off
            ? AppColors.inkMuted
            : (_outline || !dark ? AppColors.ink : Colors.white);
    final size = big ? 21.0 : 18.0;
    return Pressable(
      onTap: loading ? null : onTap,
      label: text,
      builder:
          (_, pressed) => PopBox(
            color: off ? AppColors.creamSoft : color,
            borderColor: off ? AppColors.inkMuted : AppColors.ink,
            depth: off ? 0 : 4,
            pressed: pressed,
            radius: AppRadius.md,
            minHeight: big ? 62 : 54,
            width: expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: big ? 18 : 12,
              vertical: big ? 14 : 11,
            ),
            child: Center(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child:
                  loading
                      ? SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: fg,
                        ),
                      )
                      : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: size + 4, color: fg),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            // One long word shrinks a little; it never breaks in two.
                            child:
                                text.contains(' ')
                                    ? Text(
                                      text,
                                      textAlign: TextAlign.center,
                                      style: AppText.head(size, color: fg),
                                    )
                                    : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        text,
                                        style: AppText.head(size, color: fg),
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

/// A round button with only an icon. Always give it a [label].
class RoundIconButton extends StatelessWidget {
  const RoundIconButton(
    this.icon, {
    super.key,
    required this.onTap,
    required this.label,
    this.size = 48,
    this.color = AppColors.surface,
    this.iconColor = AppColors.ink,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final double size;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    // Sits clear of the button, so it never gets between the mouse and the
    // page when someone scrolls.
    verticalOffset: size / 2 + 8,
    waitDuration: const Duration(milliseconds: 400),
    child: Pressable(
      onTap: onTap,
      label: label,
      builder:
          (_, pressed) => PopBox(
            color: color,
            radius: AppRadius.full,
            padding: EdgeInsets.zero,
            depth: 3,
            pressed: pressed,
            width: size,
            minHeight: size,
            child: SizedBox(
              height: size - 4,
              child: Icon(icon, size: size * 0.52, color: iconColor),
            ),
          ),
    ),
  );
}

/// A small text button, such as "Forgot your password?".
class AppTextButton extends StatelessWidget {
  const AppTextButton(this.text, {super.key, required this.onTap, this.icon});
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: text,
    builder:
        (_, pressed) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      16,
                      color: AppColors.primary,
                      w: FontWeight.w800,
                    ).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
  );
}

// ─── Page header ──────────────────────────────────────────────────────────────

/// The bar at the top of every page except inside an activity.
class PageHeader extends StatelessWidget implements PreferredSizeWidget {
  const PageHeader(
    this.title, {
    super.key,
    this.showBack = true,
    this.onBack,
    this.trailing,
    this.below,
    this.belowHeight = 0,
    this.height = 68,
  });
  final double height;
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// A second row, [belowHeight] high.
  final Widget? below;
  final double belowHeight;

  @override
  Size get preferredSize => Size.fromHeight(height + 2 + belowHeight);

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.pageBg,
    shape: const Border(bottom: BorderSide(color: AppColors.ink, width: 2)),
    child: SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child:
                        showBack
                            ? RoundIconButton(
                              Icons.arrow_back_rounded,
                              label: 'Go back',
                              onTap:
                                  onBack ?? () => Navigator.maybePop(context),
                            )
                            : null,
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      // Long names stay clear of the back button.
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(title, style: AppText.head(22)),
                        ),
                      ),
                    ),
                  ),
                  trailing ?? const SizedBox(width: 52),
                ],
              ),
            ),
          ),
          if (below != null) SizedBox(height: belowHeight, child: below),
        ],
      ),
    ),
  );
}

/// A heading inside a page.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.note, this.trailing});
  final String text;
  final String? note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(text, style: AppText.head(23)),
              ),
              if (note != null) ...[
                const SizedBox(height: 2),
                Text(note!, style: AppText.body(16, color: AppColors.inkSub)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

// ─── Small pieces ─────────────────────────────────────────────────────────────

/// A small label with an ink outline.
class AppTag extends StatelessWidget {
  const AppTag(
    this.text, {
    super.key,
    this.color = AppColors.creamSoft,
    this.icon,
    this.size = 16,
  });
  final String text;
  final Color color;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: AppColors.ink, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: size + 2, color: AppColors.ink),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            text,
            style: AppText.fine(size, color: AppColors.ink, w: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.fraction,
    this.color = AppColors.leaf,
    this.height = 16,
  });
  final double fraction;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(fraction.clamp(0.0, 1.0) * 100).round()}%',
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            widthFactor: fraction.clamp(0.0, 1.0),
            heightFactor: 1,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    ),
  );
}

/// A message with an icon: a problem, a tip or good news.
class NoteBox extends StatelessWidget {
  const NoteBox(
    this.text, {
    super.key,
    this.icon = Icons.info_outline_rounded,
    this.color = AppColors.sunLight,
    this.title,
    this.fine = false,
  });
  const NoteBox.problem(this.text, {super.key, this.title, this.fine = false})
    : icon = Icons.error_outline_rounded,
      color = AppColors.errorLight;

  final String text;
  final String? title;
  final IconData icon;
  final Color color;
  final bool fine;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: AppColors.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(title!, style: AppText.head(18)),
                  const SizedBox(height: 3),
                ],
                Text(
                  text,
                  style:
                      fine
                          ? AppText.fine(15, color: AppColors.ink)
                          : AppText.body(16),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// One, two or three stars out of three.
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.size = 56,
    this.color = AppColors.sun,
  });
  final int stars;
  final double size;

  /// The colour of a star that was won. Must stand out from the card behind.
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars out of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.fromLTRB(2, i == 1 ? 0 : size * 0.18, 2, 0),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.star_rounded, size: size, color: AppColors.ink),
                Icon(
                  Icons.star_rounded,
                  size: size * 0.78,
                  color: i < stars ? color : AppColors.creamSoft,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

// ─── Forms ────────────────────────────────────────────────────────────────────

/// A text box with its name above it, so the name never disappears while
/// typing.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.suffixIcon,
    this.error,
    this.autofillHints,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.capitalization = TextCapitalization.none,
    this.compact = false,
  });

  /// Less space, for a page that has to fit on a phone.
  final bool compact;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? error;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final TextAlign textAlign;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c, width: w),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(label, style: AppText.body(16, w: FontWeight.w800)),
        ),
        SizedBox(height: compact ? 3 : 6),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            autofillHints: autofillHints,
            autofocus: autofocus,
            textAlign: textAlign,
            textCapitalization: capitalization,
            autocorrect: false,
            style: AppText.body(18, w: FontWeight.w700),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppText.body(17, color: AppColors.inkMuted),
              counterText: '',
              filled: true,
              fillColor: AppColors.surface,
              prefixIcon:
                  icon != null
                      ? Icon(icon, color: AppColors.inkSub, size: 22)
                      : null,
              suffixIcon: suffixIcon,
              isDense: compact,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: compact ? 11 : 15,
              ),
              enabledBorder: border(
                error == null ? AppColors.ink : AppColors.error,
                2,
              ),
              focusedBorder: border(AppColors.lilacDeep, 3),
              border: border(AppColors.ink, 2),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    error!,
                    style: AppText.body(
                      16,
                      color: AppColors.error,
                      w: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// An on/off setting. The whole row can be tapped.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.note,
    this.icon,
  });
  final String title;
  final String? note;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 26, color: AppColors.ink),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body(17, w: FontWeight.w800)),
                  if (note != null)
                    Text(
                      note!,
                      style: AppText.body(16, color: AppColors.inkSub),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.white,
              activeTrackColor: AppColors.leafDeep,
              inactiveThumbColor: AppColors.ink,
              inactiveTrackColor: AppColors.creamSoft,
              trackOutlineColor: WidgetStateProperty.all(AppColors.ink),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Asks before stopping or leaving something. Returns true for [yes]. The big
/// button is the safe one, because that is the one children tap first.
Future<bool> askYesNo(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  required String no,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder:
        (context) => AppDialog(
          title: title,
          children: [
            Text(message, style: AppText.body(17)),
            const SizedBox(height: 20),
            AppButton(no, onTap: () => Navigator.pop(context, false)),
            const SizedBox(height: 10),
            AppButton.outline(yes, onTap: () => Navigator.pop(context, true)),
          ],
        ),
  );
  return answer ?? false;
}

/// The frame of every pop-up.
class AppDialog extends StatelessWidget {
  const AppDialog({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: PopBox(
        depth: 6,
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppText.head(23)),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A short message at the bottom of the screen.
void showNote(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: AppText.body(16, color: Colors.white, w: FontWeight.w700),
        ),
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        duration: const Duration(seconds: 5),
      ),
    );
}
