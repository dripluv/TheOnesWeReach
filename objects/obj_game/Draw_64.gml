var _ending = room == rm_shift_ending;
if (!_ending) {
    if (!opening_tutorial_is_active()) {
    if (global.toast_time > 0 && global.toast_text != "") {
        var _padding = 8;
        var _right = display_get_gui_width() - 12;
        var _top = TODO_TAB_Y + TODO_TAB_H + 8; // below the clock and the to-do tab
        // Slide left of the clipboard while it's open so they don't overlap.
        if (global.todo_anim > 0 && todo_ui_visible()) {
            var _todo_rect = todo_panel_rect();
            _right = _todo_rect[0] - 12;
        }
        var _width = string_width(global.toast_text) + _padding * 2;
        var _height = string_height(global.toast_text) + _padding * 2;
        draw_set_alpha(0.88);
        draw_set_color(c_black);
        draw_roundrect(_right - _width, _top, _right, _top + _height, false);
        draw_set_alpha(1);
        draw_set_color(c_yellow);
        draw_text(_right - _width + _padding, _top + _padding, global.toast_text);
        draw_set_color(c_white);
    }

    // ---- Game clock (top-right) ----
    // Display only. The idle-stress mechanic still runs in the background
    // (see "Idle stress timer" in character_core). Swap this block for clock art later.
    if (timer_hud_visible) {
        var _tm_x2 = display_get_gui_width() - 16;
        var _tm_y = 16;
        var _tm_secs = is_undefined(global.shift_end_time) ? SHIFT_DURATION_SECONDS
            : ceil(max(0, global.shift_end_time - global.game_time));
        var _tm_sec_part = _tm_secs mod 60;
        var _tm_text = string(_tm_secs div 60) + ":" + (_tm_sec_part < 10 ? "0" : "") + string(_tm_sec_part);
        var _tm_w = string_width(_tm_text);
        var _tm_h = string_height(_tm_text);

        draw_set_valign(fa_top);
        draw_set_halign(fa_left);
        draw_set_alpha(0.75);
        draw_set_color(c_black);
        draw_rectangle(_tm_x2 - _tm_w - 8, _tm_y - 6, _tm_x2 + 6, _tm_y + _tm_h + 6, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        draw_text(_tm_x2 - _tm_w, _tm_y, _tm_text);
    }

    // ---- Stress meter (top-left) ----
    if (stress_hud_visible) {
        var _st_raw = max(0, stress_get_percent());
        var _st_pct = min(_st_raw, 1);
        var _st_over = stress_overflow_amount();
        var _st_face = STRESS_FACE_SIZE;
        var _st_x = 16 + _st_face + 10;
        var _st_y = 16;
        var _st_w = 220;
        var _st_h = 14;
        var _st_flash = clamp(global.stress_flash_time / 1.5, 0, 1);
        // Shake a little when stress goes up.
        if (global.stress_last_change > 0 && _st_flash > 0) {
            _st_x += irandom_range(-2, 2) * _st_flash;
            _st_y += irandom_range(-1, 1) * _st_flash;
        }
        if (_st_over > 0) {
            _st_x += random_range(-1, 1) * (1 + 3 * _st_over);
            _st_y += random_range(-1, 1) * (1 + 2 * _st_over);
        }
        var _st_col = (_st_pct < 0.5)
            ? merge_colour(make_color_rgb(90, 200, 120), c_yellow, _st_pct * 2)
            : merge_colour(c_yellow, make_color_rgb(220, 60, 60), (_st_pct - 0.5) * 2);
        if (_st_over > 0) _st_col = merge_colour(make_color_rgb(220, 60, 60), make_color_rgb(120, 0, 10), 0.5 + 0.5 * sin(current_time / 90));

        var _st_left = _st_x - _st_face - 10;
        var _bar_y = _st_y + string_height("M") + 4;
        var _st_bottom = max(_st_y + _st_face, _bar_y + _st_h);

        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_alpha(1);

        var _st_spr = stress_face_sprite();
        var _st_sw = sprite_get_width(_st_spr);
        var _st_sh = sprite_get_height(_st_spr);
        var _st_scale = _st_face / max(1, _st_sw, _st_sh);
        var _st_fx = _st_left + (_st_face - _st_sw * _st_scale) * 0.5 + sprite_get_xoffset(_st_spr) * _st_scale;
        var _st_fy = _st_y + (_st_bottom - _st_y - _st_sh * _st_scale) * 0.5 + sprite_get_yoffset(_st_spr) * _st_scale;
        if (_st_over > 0) {
            _st_fx += random_range(-2, 2) * _st_over;
            _st_fy += random_range(-2, 2) * _st_over;
        }
        var _st_filter = gpu_get_texfilter();
        gpu_set_texfilter(true);
        draw_sprite_ext(_st_spr, 0, _st_fx, _st_fy, _st_scale, _st_scale, 0, merge_colour(c_white, _st_col, 0.35), 1);
        gpu_set_texfilter(_st_filter);

        draw_set_color(c_black);
        draw_set_alpha(0.6);
        draw_text(_st_x + 1, _st_y + 1, "Stress");
        draw_set_alpha(1);
        draw_set_color(c_white);
        draw_text(_st_x, _st_y, "Stress");
        draw_set_color(make_color_rgb(40, 40, 40));
        draw_rectangle(_st_x, _bar_y, _st_x + _st_w, _bar_y + _st_h, false);
        draw_set_color(_st_col);
        if (_st_pct > 0) draw_rectangle(_st_x, _bar_y, _st_x + _st_w * _st_pct, _bar_y + _st_h, false);
        draw_set_color(c_white);
        draw_rectangle(_st_x, _bar_y, _st_x + _st_w, _bar_y + _st_h, true);

        if (_st_raw > 1) {
            var _st_jit = 1 + 2 * _st_over;
            var _st_ox2 = _st_x + _st_w * _st_raw + random_range(-2, 2) * _st_over;
            draw_set_color(_st_col);
            draw_set_alpha(0.75 + 0.25 * sin(current_time / 60));
            draw_rectangle(_st_x + _st_w - 1, _bar_y + random_range(-_st_jit, _st_jit), _st_ox2, _bar_y + _st_h + random_range(-_st_jit, _st_jit), false);
            draw_set_alpha(1);
        }

        // "+3" / "-5" pop-up that floats up and fades.
        if (_st_flash > 0 && global.stress_last_change != 0) {
            var _st_txt = (global.stress_last_change > 0 ? "+" : "") + string(global.stress_last_change);
            draw_set_alpha(_st_flash);
            draw_set_color(global.stress_last_change > 0 ? make_color_rgb(255, 90, 90) : make_color_rgb(110, 230, 140));
            draw_text(_st_x + _st_w * (STRESS_MAX / STRESS_BAR_FULL) + 14, _bar_y - 4 - (1 - _st_flash) * 12, _st_txt);
        }
        draw_set_alpha(1);
        draw_set_color(c_white);
    }

    // To-do tab + clipboard (top right, under the clock).
    todo_draw_gui();

    // Temporary item inventory. It is drawn before dialogue so a dialogue box can
    // naturally cover it while the player is talking.
    inventory_draw_gui();
    tourniquet_minigame_draw();
    cpr_minigame_draw();
    gauze_minigame_draw();
    box_breath_draw();
    // Rescue deadlines continue in Step, without displaying the countdown.

    }
    intro_cover_draw();
    if (opening_tutorial_is_active()) opening_tutorial_draw();
}

if (dialogue_active) {
    var _gui_width = display_get_gui_width();
    var _gui_height = display_get_gui_height();
    var _margin = max(16, floor(_gui_width * 0.03));
    var _pad = 20;
    var _line_step = string_height("Mg") + 6;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    // ---- Pop-in animation curves (0 -> 1) ----
    var _t = clamp(dialogue_portrait_anim, 0, 1);
    var _ease_out = 1 - power(1 - _t, 3);
    var _c1 = 1.70158;
    var _c3 = _c1 + 1;
    var _ease_back = 1 + _c3 * power(_t - 1, 3) + _c1 * power(_t - 1, 2); // overshoots slightly

    // Optional light dim over the world (off by default).
    if (dialogue_screen_dim > 0) {
        draw_set_color(c_black);
        draw_set_alpha(dialogue_screen_dim * _ease_out);
        draw_rectangle(0, 0, _gui_width, _gui_height, false);
    }

    // ---- Layout: portrait column on the left, text box to its right ----
    var _portrait_col_w = floor(_gui_width * 0.22);
    var _box_x1 = _margin + _portrait_col_w;
    var _box_x2 = _gui_width - _margin;
    var _text_x = _box_x1 + _pad;
    var _text_w = _box_x2 - _box_x1 - _pad * 2;

    // Size the box to fit the full line / option list so it never grows mid-typing.
    var _body_h = dialogue_show_body ? string_height_ext(dialogue_entry.body, _line_step, _text_w) : 0;
    var _opts_h = dialogue_show_body ? 0 : _line_step + 18;
    for (var _j = 0; _j < array_length(dialogue_options); ++_j) {
        var _o = dialogue_options[_j];
        var _o_label = _o.is_action ? "[" + _o.text + "]" : _o.text;
        _opts_h += string_height_ext("> " + _o_label, _line_step, _text_w) + 16;
    }
    var _box_h = opening_tutorial_is_active() ? opening_tutorial_box_height()
        : max(floor(_gui_height * 0.24), max(_body_h, _opts_h) + _pad * 2);
    var _slide = (1 - _ease_out) * 24;
    var _box_y2 = _gui_height - _margin + _slide;
    var _box_y1 = _box_y2 - _box_h;

    // ---- Text box ----
    draw_set_alpha(dialogue_box_alpha * _ease_out);
    draw_set_color(dialogue_box_color);
    draw_rectangle(_box_x1, _box_y1, _box_x2, _box_y2, false);
    draw_set_alpha(_ease_out);
    draw_set_color(dialogue_box_border_color);
    draw_rectangle(_box_x1, _box_y1, _box_x2, _box_y2, true);
    draw_rectangle(_box_x1 + 1, _box_y1 + 1, _box_x2 - 1, _box_y2 - 1, true);

    // ---- Name plate ----
    if (dialogue_speaker_name != "") {
        var _np_w = string_width(dialogue_speaker_name) + 24;
        var _np_h = _line_step + 8;
        var _np_x1 = _box_x1 + 12;
        var _np_y1 = _box_y1 - _np_h + 4;
        draw_set_alpha(min(1, dialogue_box_alpha + 0.1) * _ease_out);
        draw_set_color(dialogue_box_color);
        draw_rectangle(_np_x1, _np_y1, _np_x1 + _np_w, _np_y1 + _np_h, false);
        draw_set_alpha(_ease_out);
        draw_set_color(dialogue_box_border_color);
        draw_rectangle(_np_x1, _np_y1, _np_x1 + _np_w, _np_y1 + _np_h, true);
        draw_set_color(c_yellow);
        draw_text(_np_x1 + 12, _np_y1 + 7, dialogue_speaker_name);
    }

    // ---- Portrait (slides in from the left with a little pop) ----
    if (dialogue_portrait != -1 && sprite_exists(dialogue_portrait)) {
        var _spr_w = sprite_get_width(dialogue_portrait);
        var _spr_h = sprite_get_height(dialogue_portrait);
        var _scale = (_gui_height * dialogue_portrait_height) / max(1, _spr_h);
        if (_scale >= 1) _scale = floor(_scale); // keep pixel art crisp
        _scale *= lerp(0.85, 1, _ease_back);

        var _center_x = _margin + _portrait_col_w * 0.5 - (1 - _ease_out) * 80;
        var _bottom_y = _box_y2;
        var _draw_x = _center_x - _spr_w * _scale * 0.5 + sprite_get_xoffset(dialogue_portrait) * _scale;
        var _draw_y = _bottom_y - _spr_h * _scale + sprite_get_yoffset(dialogue_portrait) * _scale;

        var _old_filter = gpu_get_texfilter();
        gpu_set_texfilter(false);
        // Match the world animation when possible; explicit portraits animate too.
        var _portrait_frame = 0;
        if (instance_exists(dialogue_owner) && dialogue_owner.sprite_index == dialogue_portrait) {
            _portrait_frame = dialogue_owner.image_index;
        } else {
            var _portrait_speed = sprite_get_speed(dialogue_portrait);
            if (sprite_get_speed_type(dialogue_portrait) == spritespeed_framespergameframe) {
                _portrait_speed *= game_get_speed(gamespeed_fps);
            }
            _portrait_frame = (current_time * 0.001 * _portrait_speed) mod max(1, sprite_get_number(dialogue_portrait));
        }
        // Soft drop shadow, then the portrait.
        draw_sprite_ext(dialogue_portrait, _portrait_frame, _draw_x + 6, _draw_y + 6, _scale, _scale, 0, c_black, 0.35 * _ease_out);
        draw_sprite_ext(dialogue_portrait, _portrait_frame, _draw_x, _draw_y, _scale, _scale, 0, c_white, _ease_out);
        gpu_set_texfilter(_old_filter);
    }

    var _entry_image = variable_struct_exists(dialogue_entry, "image") ? dialogue_entry.image : -1;
    if (is_array(_entry_image)) _entry_image = _entry_image[floor(current_time / 1500) mod array_length(_entry_image)];
    if (_entry_image != -1 && sprite_exists(_entry_image)) {
        var _img = _entry_image;
        var _img_w = sprite_get_width(_img);
        var _img_h = sprite_get_height(_img);
        var _img_scale = (_gui_height * 0.2) / max(1, _img_h);
        if (_img_scale >= 1) _img_scale = floor(_img_scale);
        var _frame_pad = 14;
        var _frame_w = _img_w * _img_scale + _frame_pad * 2;
        var _frame_h = _img_h * _img_scale + _frame_pad * 2;
        var _frame_x2 = _box_x2;
        var _frame_x1 = _frame_x2 - _frame_w;
        var _frame_y2 = _box_y1 - 10;
        var _frame_y1 = _frame_y2 - _frame_h;
        draw_set_alpha(dialogue_box_alpha * _ease_out);
        draw_set_color(dialogue_box_color);
        draw_rectangle(_frame_x1, _frame_y1, _frame_x2, _frame_y2, false);
        draw_set_alpha(_ease_out);
        draw_set_color(dialogue_box_border_color);
        draw_rectangle(_frame_x1, _frame_y1, _frame_x2, _frame_y2, true);
        var _img_filter = gpu_get_texfilter();
        gpu_set_texfilter(false);
        draw_sprite_ext(_img, 0, _frame_x1 + _frame_pad + sprite_get_xoffset(_img) * _img_scale, _frame_y1 + _frame_pad + sprite_get_yoffset(_img) * _img_scale, _img_scale, _img_scale, 0, c_white, _ease_out);
        gpu_set_texfilter(_img_filter);
        draw_set_alpha(1);
    }

    // ---- Text / choices ----
    var _content_y = _box_y1 + _pad;
    draw_set_alpha(1);
    draw_set_color(c_white);
    if (dialogue_stage == "TYPING" || dialogue_stage == "HOLD") {
        var _visible_text = string_copy(dialogue_entry.body, 1, dialogue_reveal_count);
        // NPC lines get fuzzier as stress rises (see "Stress effects" in character_core).
        draw_text_stress_fuzzy(_text_x, _content_y, _visible_text, _line_step, _text_w, !_ending);
    } else if (dialogue_stage == "CHOICES") {
        var _option_y = _content_y;
        if (!dialogue_show_body) {
            draw_set_color(c_ltgray);
            draw_text(_text_x, _option_y, "Ask another question or leave:");
            _option_y += _line_step + 18;
        }
        dialogue_option_rects = [];
        for (var _i = 0; _i < array_length(dialogue_options); ++_i) {
            var _option = dialogue_options[_i];
            var _prefix = (_i == dialogue_selected_option) ? "> " : "  ";
            var _label = _option.is_action ? "[" + _option.text + "]" : _option.text;
            var _opt_h = string_height_ext(_prefix + _label, _line_step, _text_w);
            // Clickable area for this option (checked by obj_game Step).
            var _rx1 = _text_x - 8;
            var _ry1 = _option_y - 6;
            var _rx2 = _box_x2 - _pad + 8;
            var _ry2 = _option_y + _opt_h + 6;
            dialogue_option_rects[_i] = [_rx1, _ry1, _rx2, _ry2];
            if (_i == dialogue_hover_option) {
                draw_set_alpha(_option.disabled ? 0.10 : 0.18);
                draw_set_color(_option.disabled ? c_gray : c_yellow);
                draw_rectangle(_rx1, _ry1, _rx2, _ry2, false);
                draw_set_alpha(1);
            }
            draw_set_color(_option.disabled
                ? make_color_rgb(110, 110, 120)
                : ((_i == dialogue_selected_option) ? c_yellow : (_option.is_action ? c_ltgray : c_white)));
            draw_text_ext(_text_x, _option_y, _prefix + _label, _line_step, _text_w);
            _option_y += _opt_h + 16;
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// Breakdown cutscene draws over everything (placeholder until the artists' version is in).
if (!_ending) breakdown_draw_gui();
