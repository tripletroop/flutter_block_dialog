import 'package:block_dialog/src/core/block_dialog_content.dart';
import 'package:block_dialog/src/core/block_dialog_controller.dart';
import 'package:block_dialog/src/layout/block_row.dart';
import 'package:block_dialog/src/layout/blocks/block_button.dart';
import 'package:block_dialog/src/layout/blocks/block_text.dart';
import 'package:block_dialog/src/models/blocks_result.dart';
import 'package:block_dialog/src/theme/dialog_config.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How a block dialog is placed on screen.
enum BlockDialogPresentation {
  /// Centered on screen.
  dialog,

  /// At the bottom of the screen. Can be dismissed by dragging down when
  /// the barrier is dismissible.
  sheet,
}

/// Host widget that renders the dialog, dimmed barrier, and content.
///
/// [T] is the payload type of the result popped from the route.
class BlockDialogHost<T> extends StatefulWidget {
  /// Create a host.
  const BlockDialogHost({
    super.key,
    required this.rows,
    this.configs = const DialogConfig(),
    this.barrierDismissible = true,
    this.barrierLabel,
    this.errorBuilder,
    this.presentation = BlockDialogPresentation.dialog,
  });

  /// Blocks laid out inside the dialog.
  final List<BlockRow> rows;

  /// Visual styling and animation configuration.
  final DialogConfig configs;

  /// Optional custom error builder for displaying validation errors.
  final BlockErrorBuilder? errorBuilder;

  /// Whether tapping the barrier should dismiss the dialog.
  final bool barrierDismissible;

  /// Label announced by screen readers for the barrier.
  final String? barrierLabel;

  /// Where the dialog is placed.
  final BlockDialogPresentation presentation;

  @override
  State<BlockDialogHost<T>> createState() => _BlockDialogHostState<T>();
}

class _BlockDialogHostState<T> extends State<BlockDialogHost<T>>
    with SingleTickerProviderStateMixin {
  late final BlockDialogController _controller = BlockDialogController(
    onAnimateOutComplete: (result) {
      if (mounted) Navigator.of(context).pop(result.cast<T>());
    },
  );
  late final AnimationController _animationController;
  late final CurvedAnimation _barrierAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.configs.animationDuration,
      reverseDuration: widget.configs.animationDuration * 0.7,
    );
    _barrierAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _controller.initialize(
      rows: widget.rows,
      animationController: _animationController,
      textDirection: widget.configs.textDirection,
      config: widget.configs,
    );
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.animateIn();
    });
  }

  @override
  void didUpdateWidget(BlockDialogHost<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = widget.configs.animationDuration;
    if (duration != oldWidget.configs.animationDuration) {
      _animationController
        ..duration = duration
        ..reverseDuration = duration * 0.7;
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _barrierAnimation.dispose();
    // Also disposes the animation controller and the blocks.
    _controller.dispose();
    super.dispose();
  }

  void _cancel([Object? payload]) {
    if (_controller.isAnimating) return;
    _controller.animateOut(
      BlocksResult<Object?>(
        dismissReason: DismissReason.canceled,
        values: const {},
        payload: payload,
      ),
    );
  }

  /// Escape cancels a dismissible dialog. Enter triggers the first enabled
  /// positive button, unless a control (text field, button, dropdown…) has
  /// the keyboard focus.
  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return false;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (!widget.barrierDismissible) return false;
      _cancel();
      return true;
    }
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter) {
      return false;
    }
    if (FocusManager.instance.primaryFocus is! FocusScopeNode) return false;
    final positive = _controller.rows
        .expand((row) => row.blocks)
        .whereType<BlockButton>()
        .where(
          (button) =>
              button.isPositive &&
              button.visible &&
              button.enabled &&
              !button.isLoading,
        )
        .firstOrNull;
    if (positive == null) return false;
    positive.handleTap(_controller);
    return true;
  }

  String? _dialogTitle() {
    for (final block in _controller.rows.expand((row) => row.blocks)) {
      if (block is BlockText && block.isDialogTitle && block.visible) {
        return block.text;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final availableHeight =
        (mediaQuery.size.height - mediaQuery.viewInsets.bottom).clamp(
          0.0,
          double.infinity,
        );
    final localizations = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    final barrierColor = widget.configs.barrierColor;
    final isSheet = widget.presentation == BlockDialogPresentation.sheet;

    Widget dialog = Dialog(
      insetPadding: isSheet
          ? const EdgeInsets.only(bottom: 16)
          : EdgeInsets.zero,
      alignment: isSheet ? Alignment.bottomCenter : null,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: availableHeight),
        child: ListenableBuilder(
          listenable: _controller.layoutListenable,
          builder: (context, child) => Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: _dialogTitle() ?? localizations?.dialogLabel,
            child: child,
          ),
          // Taps between blocks must not reach the barrier behind.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () {},
            child: BlockDialogContent(
              rows: widget.rows,
              configs: widget.configs,
              controller: _controller,
              errorBuilder: widget.errorBuilder,
            ),
          ),
        ),
      ),
    );

    if (isSheet && widget.barrierDismissible) {
      dialog = GestureDetector(
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 700) _cancel();
        },
        child: dialog,
      );
    }

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _cancel(result);
      },
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: widget.barrierDismissible
                      ? (widget.barrierLabel ??
                            localizations?.modalBarrierDismissLabel)
                      : null,
                  onTap: widget.barrierDismissible ? _cancel : null,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.barrierDismissible ? _cancel : () {},
                    child: AnimatedBuilder(
                      animation: _barrierAnimation,
                      builder: (_, _) => ColoredBox(
                        color: Color.lerp(
                          Colors.transparent,
                          barrierColor,
                          _controller.isReplacingRows
                              ? 1.0
                              : _barrierAnimation.value,
                        )!,
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: isSheet ? Alignment.bottomCenter : Alignment.center,
                child: SafeArea(child: dialog),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
