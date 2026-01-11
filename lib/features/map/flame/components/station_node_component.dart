import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import 'package:bioquest/features/content/domain/world.dart';

enum StationNodeState { unlocked, locked, completed1, completed2, completed3 }

typedef StationNodeCallback = void Function(Station station);

class StationNodeComponent extends SpriteComponent with TapCallbacks {
  StationNodeComponent({
    required this.station,
    required StationNodeState state,
    required Vector2 size,
    required Map<StationNodeState, Sprite> sprites,
    required this.onTap,
    required this.onLongPress,
    required this.onLockedTap,
    required this.reduceMotion,
    this.highlighted = false,
  }) : _state = state,
       _sprites = sprites,
       super(size: size, anchor: Anchor.center);

  final Station station;
  final StationNodeCallback onTap;
  final StationNodeCallback onLongPress;
  final StationNodeCallback onLockedTap;
  final bool reduceMotion;

  StationNodeState _state;
  Map<StationNodeState, Sprite> _sprites;
  bool highlighted;
  bool _handledLongPress = false;
  Effect? _highlightEffect;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _applySprite();
    _applyHighlight();
  }

  void updateVisuals({
    required StationNodeState state,
    required Vector2 size,
    required bool highlighted,
    required Map<StationNodeState, Sprite> sprites,
  }) {
    _sprites = sprites;
    if (_state != state) {
      _state = state;
      _applySprite();
    }
    this.highlighted = highlighted;
    if (this.size != size) {
      this.size = size;
    }
    _applyHighlight();
  }

  bool get _isUnlocked => _state != StationNodeState.locked;

  @override
  void onTapDown(TapDownEvent event) {
    _handledLongPress = false;
  }

  @override
  void onLongTapDown(TapDownEvent event) {
    _handledLongPress = true;
    if (_isUnlocked) {
      onLongPress(station);
    } else {
      onLockedTap(station);
    }
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (_handledLongPress) {
      _handledLongPress = false;
      return;
    }
    if (_isUnlocked) {
      onTap(station);
    } else {
      onLockedTap(station);
    }
    _playTapFeedback();
  }

  void _applySprite() {
    sprite = _sprites[_state];
  }

  void _applyHighlight() {
    _highlightEffect?.removeFromParent();
    _highlightEffect = null;
    if (!highlighted) {
      scale = Vector2.all(1.0);
      return;
    }
    if (reduceMotion) {
      scale = Vector2.all(1.05);
      return;
    }
    final effect = ScaleEffect.to(
      Vector2.all(1.06),
      EffectController(
        duration: 1.4,
        reverseDuration: 1.4,
        curve: Curves.easeInOut,
        infinite: true,
      ),
    );
    _highlightEffect = effect;
    add(effect);
  }

  void _playTapFeedback() {
    if (reduceMotion) {
      return;
    }
    add(
      ScaleEffect.to(
        Vector2.all(0.92),
        EffectController(
          duration: 0.08,
          reverseDuration: 0.1,
          curve: Curves.easeOut,
        ),
      ),
    );
  }
}
