function UI_LayerVisible(_name, _visible) {
    var _layer = layer_get_id(_name);
    if (_layer != -1) layer_set_visible(_layer, _visible);
}

function UI_SyncLayers(_game) {
    var _gameplay = room == rm_gameplay;
    UI_LayerVisible("UI_TITLE", room == rm_title);
    UI_LayerVisible("UI_ENDING", room == rm_ending);
    UI_LayerVisible("UI_HUD", _gameplay);
    UI_LayerVisible("UI_TIMER", _gameplay && _game.ui_popup == UiPopup.NONE);
    UI_LayerVisible("UI_INVENTORY", _gameplay && _game.inventory_expanded && _game.ui_popup == UiPopup.NONE);
    UI_LayerVisible("UI_DIALOGUE", _gameplay && _game.ui_popup == UiPopup.DIALOGUE);
    UI_LayerVisible("UI_SETTINGS", _gameplay && _game.ui_popup == UiPopup.SETTINGS);
    UI_LayerVisible("UI_DEBUG", _game.config.debug_mode && _game.debug_show && (room == rm_gameplay || room == rm_ending));
}

function UI_InstanceBounds(_instance) {
    var _width = sprite_get_width(_instance.sprite_index) * abs(_instance.image_xscale);
    var _height = sprite_get_height(_instance.sprite_index) * abs(_instance.image_yscale);
    return {
        left: _instance.x - _width * 0.5,
        top: _instance.y - _height * 0.5,
        right: _instance.x + _width * 0.5,
        bottom: _instance.y + _height * 0.5,
        width: _width,
        height: _height
    };
}

function UI_PointInInstance(_x, _y, _instance) {
    if (!instance_exists(_instance) || _instance.sprite_index == -1) return false;
    var _bounds = UI_InstanceBounds(_instance);
    return Point_In_Rect(_x, _y, _bounds.left, _bounds.top, _bounds.right, _bounds.bottom);
}

function UI_SpeakerName(_game) {
    if (!_game.dialogue.active || is_undefined(_game.dialogue.node)) return "";
    var _speaker_id = _game.dialogue.node.speaker;
    if (!struct_exists(_game.definitions.speakers, _speaker_id)) return _speaker_id;
    return struct_get(_game.definitions.speakers, _speaker_id).display_name;
}

function UI_SelectedItemName(_game) {
    if (_game.state.selected_item == "" || !struct_exists(_game.definitions.items, _game.state.selected_item)) return "Empty";
    return struct_get(_game.definitions.items, _game.state.selected_item).display_name;
}

function UI_ButtonShown(_game, _button) {
    switch (_button.action_id) {
        case "dialogue_choice":
            return _game.dialogue.active && _game.dialogue.presentation.stage == "CHOICES"
                && _button.item_index < array_length(_game.dialogue.visible_choices);
        case "dialogue_continue":
            return _game.dialogue.active && (_game.dialogue.presentation.stage != "CHOICES"
                || array_length(_game.dialogue.visible_choices) == 0);
        case "inventory_prev":
            return _game.inventory_page > 0;
        case "inventory_next":
            return (_game.inventory_page + 1) * 3 < array_length(_game.state.inventory);
    }
    return true;
}

function UI_ButtonLabel(_game, _button) {
    switch (_button.action_id) {
        case "dialogue_choice":
            if (_button.item_index < array_length(_game.dialogue.visible_choices)) return _game.dialogue.visible_choices[_button.item_index].text;
            return "";
        case "dialogue_continue":
            if (!_game.dialogue.active) return "";
            if (_game.dialogue.presentation.stage == "CHOICES") return "Close";
            if (_game.dialogue.presentation.stage == "TYPING") return "Show page";
            if (_game.dialogue.presentation.page_index + 1 < array_length(_game.dialogue.presentation.pages)) return "Next page";
            if (array_length(_game.dialogue.visible_choices) > 0) return "Choices";
            return array_length(_game.dialogue.node.choices) > 0 || _game.dialogue.node.next == "END" || _game.dialogue.node.next == "CANCEL" ? "Close" : "Continue";
        case "settings_window":
            var _size = _game.window_sizes[_game.settings.window_index];
            return "Window: " + string(_size.width) + " x " + string(_size.height);
        case "inventory_toggle":
            return UI_SelectedItemName(_game) + "  [Tab]";
        case "inventory_prev": return "<";
        case "inventory_next": return ">";
    }
    return _button.label;
}

function UI_ButtonActivate(_game, _button) {
    switch (_button.action_id) {
        case "settings_open":
            _game.ui_popup = UiPopup.SETTINGS;
            _game.inventory_expanded = false;
            return;
        case "settings_close":
            _game.ui_popup = UiPopup.NONE;
            _game.ui_drag_slider = "";
            return;
        case "settings_window":
            _game.settings.window_index = (_game.settings.window_index + 1) mod array_length(_game.window_sizes);
            var _size = _game.window_sizes[_game.settings.window_index];
            window_set_size(_size.width, _size.height);
            window_center();
            return;
        case "settings_exit":
            game_end();
            return;
        case "inventory_toggle":
            _game.inventory_expanded = !_game.inventory_expanded;
            return;
        case "inventory_prev":
            _game.inventory_page = max(0, _game.inventory_page - 1);
            return;
        case "inventory_next":
            _game.inventory_page += 1;
            return;
        case "dialogue_choice":
            Dialogue_Choose(_game, _button.item_index);
            return;
        case "dialogue_continue":
            DialoguePresentation_Advance(_game);
            return;
        case "title_start": _game.start_new_run(); return;
        case "title_exit": game_end(); return;
        case "ending_restart": _game.restart_run(); return;
        case "ending_title": _game.return_to_title();
            return;
    }
}

function UI_UpdateSlider(_game, _slider, _mouse_x) {
    var _bounds = UI_InstanceBounds(_slider);
    var _value = clamp((_mouse_x - _bounds.left - 12) / max(1, _bounds.width - 24), 0, 1);
    if (_slider.setting_id == "bgm") _game.settings.bgm = _value;
    if (_slider.setting_id == "sfx") _game.settings.sfx = _value;
}

function UI_ProcessInput(_game, _mouse_x, _mouse_y, _pressed, _held) {
    var _consumed = false;

    if (room == rm_title || room == rm_ending) {
        if (!_pressed) return false;
        var _prefix = room == rm_title ? "title_" : "ending_";
        for (var m = 0; m < instance_number(obj_ui_button); ++m) {
            var _menu_button = instance_find(obj_ui_button, m);
            if (string_pos(_prefix, _menu_button.action_id) == 1 && UI_PointInInstance(_mouse_x, _mouse_y, _menu_button)) {
                UI_ButtonActivate(_game, _menu_button);
                return true;
            }
        }
        return false;
    }

    if (_game.ui_popup == UiPopup.DIALOGUE) {
        _consumed = _pressed;
        if (_pressed) {
            if (_game.dialogue.presentation.stage != "CHOICES") {
                for (var t = 0; t < instance_number(obj_ui_label); ++t) {
                    var _text_region = instance_find(obj_ui_label, t);
                    if (_text_region.role == "dialogue_text" && UI_PointInInstance(_mouse_x, _mouse_y, _text_region)) {
                        DialoguePresentation_Advance(_game);
                        return true;
                    }
                }
            }
            var _button_count = instance_number(obj_ui_button);
            for (var d = 0; d < _button_count; ++d) {
                var _dialogue_button = instance_find(obj_ui_button, d);
                if (string_pos("dialogue_", _dialogue_button.action_id) != 1) continue;
                if (UI_ButtonShown(_game, _dialogue_button) && UI_PointInInstance(_mouse_x, _mouse_y, _dialogue_button)) {
                    UI_ButtonActivate(_game, _dialogue_button);
                    break;
                }
            }
        }
        return _consumed;
    }

    if (_game.ui_popup == UiPopup.SETTINGS) {
        _consumed = _pressed || _held;
        var _slider_count = instance_number(obj_ui_slider);
        if (_pressed) {
            _game.ui_drag_slider = "";
            for (var s = 0; s < _slider_count; ++s) {
                var _slider = instance_find(obj_ui_slider, s);
                if (UI_PointInInstance(_mouse_x, _mouse_y, _slider)) {
                    _game.ui_drag_slider = _slider.setting_id;
                    UI_UpdateSlider(_game, _slider, _mouse_x);
                    break;
                }
            }
        }
        if (_held && _game.ui_drag_slider != "") {
            for (var h = 0; h < _slider_count; ++h) {
                var _held_slider = instance_find(obj_ui_slider, h);
                if (_held_slider.setting_id == _game.ui_drag_slider) UI_UpdateSlider(_game, _held_slider, _mouse_x);
            }
        }
        if (!_held) _game.ui_drag_slider = "";
        if (_pressed && _game.ui_drag_slider == "") {
            var _settings_button_count = instance_number(obj_ui_button);
            for (var b = 0; b < _settings_button_count; ++b) {
                var _settings_button = instance_find(obj_ui_button, b);
                if (string_pos("settings_", _settings_button.action_id) != 1) continue;
                if (UI_PointInInstance(_mouse_x, _mouse_y, _settings_button)) {
                    UI_ButtonActivate(_game, _settings_button);
                    break;
                }
            }
        }
        return _consumed;
    }

    if (!_pressed) return false;

    var _icon_count = instance_number(obj_ui_icon_button);
    for (var i = 0; i < _icon_count; ++i) {
        var _icon = instance_find(obj_ui_icon_button, i);
        if (UI_PointInInstance(_mouse_x, _mouse_y, _icon)) {
            UI_ButtonActivate(_game, _icon);
            return true;
        }
    }

    var _button_count = instance_number(obj_ui_button);
    for (var j = 0; j < _button_count; ++j) {
        var _button = instance_find(obj_ui_button, j);
        if (_button.action_id != "inventory_toggle" && _button.action_id != "inventory_prev" && _button.action_id != "inventory_next") continue;
        if (UI_ButtonShown(_game, _button) && UI_PointInInstance(_mouse_x, _mouse_y, _button)) {
            UI_ButtonActivate(_game, _button);
            return true;
        }
    }

    if (_game.inventory_expanded) {
        var _slot_count = instance_number(obj_ui_item_slot);
        for (var k = 0; k < _slot_count; ++k) {
            var _slot = instance_find(obj_ui_item_slot, k);
            if (UI_PointInInstance(_mouse_x, _mouse_y, _slot)) {
                var _inventory_index = _game.inventory_page * 3 + _slot.slot_index;
                if (_inventory_index < array_length(_game.state.inventory)) Inventory_Select(_game.state, _game.state.inventory[_inventory_index]);
                return true;
            }
        }
        var _panel_count = instance_number(obj_ui_panel);
        for (var p = 0; p < _panel_count; ++p) {
            var _panel = instance_find(obj_ui_panel, p);
            if (_panel.role == "inventory_panel" && UI_PointInInstance(_mouse_x, _mouse_y, _panel)) return true;
        }
    }
    return false;
}

function UI_FaceFrame(_stress) {
    return _stress < 34 ? 0 : (_stress < 67 ? 1 : 2);
}

function UI_DrawButtonSprite(_button, _game, _with_label) {
    if (!UI_ButtonShown(_game, _button)) return;
    var _x = device_mouse_x_to_gui(0);
    var _y = device_mouse_y_to_gui(0);
    var _hovered = UI_PointInInstance(_x, _y, _button);
    _button.image_blend = _hovered ? make_colour_rgb(145, 188, 194) : c_white;
    _button.image_alpha = mouse_check_button(mb_left) && _hovered ? 0.82 : 1;
    draw_self();
    _button.image_blend = c_white;
    _button.image_alpha = 1;
    if (!_with_label) return;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(make_colour_rgb(236, 230, 211));
    draw_set_font(string_pos("dialogue_", _button.action_id) == 1 ? _game.dialogue_font : -1);
    var _label = UI_ButtonLabel(_game, _button);
    var _bounds = UI_InstanceBounds(_button);
    if (string_pos("dialogue_choice", _button.action_id) == 1) {
        var _text_height = string_height_ext(_label, 3, _bounds.width - 24);
        if (_text_height > _bounds.height - 8 && _game.config.debug_mode) _game.debug_message = "UI TEXT OVERFLOW: dialogue choice " + _label;
        draw_set_valign(fa_top);
        draw_text_ext(_button.x, _bounds.top + max(4, (_bounds.height - _text_height) * 0.5), _label, 3, _bounds.width - 24);
    } else {
        if (string_width(_label) > _bounds.width - 16 && _game.config.debug_mode) {
            _game.debug_message = "UI TEXT OVERFLOW: " + _button.action_id + " / " + _label;
        }
        var _text_x = _button.x;
        if (_button.action_id == "inventory_toggle" && _game.state.selected_item != ""
            && struct_exists(_game.definitions.items, _game.state.selected_item)) {
            var _item = struct_get(_game.definitions.items, _game.state.selected_item);
            draw_sprite_ext(_item.icon_sprite, 0, _bounds.left + 28, _button.y, 0.5, 0.5, 0, c_white, 1);
            _text_x += 18;
        }
        draw_text(_text_x, _button.y, _label);
    }
    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
