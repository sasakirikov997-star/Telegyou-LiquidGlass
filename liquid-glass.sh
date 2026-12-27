#!/usr/bin/env bash
set -euo pipefail
ROOT="TMessagesProj/src/main/java/org/telegram/messenger"
mkdir -p "$ROOT"
cat > "$ROOT/TelegyouSettingsActivity.java" <<'JAVA'
package org.telegram.messenger;

import android.app.Activity;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.animation.DecelerateInterpolator;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.Switch;
import android.widget.TextView;

public class TelegyouSettingsActivity extends Activity {
    private SharedPreferences prefs;
    private LinearLayout root;
    private int text, muted, accent, stroke;
    private boolean dark;

    @Override public void onCreate(Bundle state) {
        if (Build.VERSION.SDK_INT >= 29) setTheme(android.R.style.Theme_DeviceDefault_DayNight);
        super.onCreate(state);
        prefs = getSharedPreferences("telegyou", MODE_PRIVATE);
        dark = (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES;
        text = dark ? 0xFFF7F7FC : 0xFF20212A;
        muted = dark ? 0xFFB8BBC8 : 0xFF6D7180;
        accent = prefs.getInt("lg_accent", 0xFF9B8CFF);
        stroke = dark ? 0x55FFFFFF : 0x66FFFFFF;
        getWindow().setStatusBarColor(dark ? 0xFF171821 : 0xFFE9EAF2);
        getWindow().setNavigationBarColor(dark ? 0xFF171821 : 0xFFE9EAF2);

        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(16), dp(8), dp(16), dp(24));
        root.setBackground(new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                dark ? new int[]{0xFF171923, 0xFF25253A, 0xFF171923} : new int[]{0xFFF1F2F8, 0xFFE4E7F2, 0xFFF7F7FB}));
        TextView header = label("Кастомка", 29, text, true);
        header.setPadding(dp(4), dp(18), dp(4), dp(4));
        root.addView(header);
        TextView sub = label("Liquid Glass · внешний вид и поведение", 14, muted, false);
        sub.setPadding(dp(4), 0, dp(4), dp(18));
        root.addView(sub);

        ScrollView scroll = new ScrollView(this);
        scroll.setClipToPadding(false);
        scroll.addView(root);
        setContentView(scroll);

        section("Жидкое стекло");
        toggle("lg_enabled", "Liquid Glass", "Стеклянные поверхности и мягкие блики", true);
        toggle("lg_reflections", "Отражения и блики", "Световой кант и переливы на карточках", true);
        toggle("lg_motion", "Живые анимации", "Плавное появление и движение элементов", true);
        toggle("lg_blur", "Эффект матового стекла", "Полупрозрачные поверхности с имитацией глубины", true);
        slider("Интенсивность стекла", "lg_intensity", 0, 100, 72, "%");
        slider("Скругление панелей", "lg_radius", 12, 36, 26, " dp");

        section("Цвет и темы");
        choice("Акцентный цвет", new int[]{0xFF9B8CFF,0xFF78BDF8,0xFF77D9C2,0xFFFF9DB5,0xFFFFC477,0xFFE7E9F2});
        toggle("lg_auto_theme", "Авто светлая / тёмная", "Следовать системной теме Android", true);

        section("Интерфейс");
        toggle("lg_chat_bubbles", "Стеклянные панели чатов", "Оформление пузырей и панели ввода", true);
        toggle("lg_chat_list", "Стеклянный список чатов", "Полупрозрачные строки и мягкие разделители", true);
        toggle("lg_profiles", "Стеклянные профили", "Карточки профиля и панели действий", true);
        toggle("lg_bottom_bar", "Плавающая нижняя панель", "Отступы и эффект плавающей панели", true);
        toggle("lg_compact", "Компактные элементы", "Чуть плотнее список и панели", false);

        section("Предпросмотр");
        previewCard();

        section("Режим призрака");
        toggle("no_read", "Не отмечать прочитанным", "Не отправлять отметку о прочтении", true);
        toggle("no_stories", "Анонимные истории", "Не отправлять просмотр истории", true);
        toggle("no_typing", "Скрыть «печатает…»", "Не отправлять статус набора текста", true);
        toggle("no_online", "Скрыть статус «в сети»", "Стараться не обновлять онлайн-статус", true);
        toggle("keep_deleted", "Сохранять удалённые", "Сохранять локальные отметки об удалении", true);

        section("Сброс");
        action("Сбросить оформление", "Вернуть стандартные параметры Liquid Glass", () -> {
            prefs.edit().remove("lg_enabled").remove("lg_reflections").remove("lg_motion").remove("lg_blur")
                .remove("lg_intensity").remove("lg_radius").remove("lg_accent").remove("lg_auto_theme")
                .remove("lg_chat_bubbles").remove("lg_chat_list").remove("lg_profiles").remove("lg_bottom_bar")
                .remove("lg_compact").apply();
            recreate();
        });
        action("Обновить значки", "Перезапросить данные значков профиля", () -> {
            try { BadgeManager.forceRefresh(); } catch (Throwable ignored) {}
        });
    }

    private void section(String title) {
        TextView v = label(title, 17, accent, true);
        v.setPadding(dp(5), dp(20), dp(5), dp(9));
        root.addView(v);
    }

    private void toggle(String key, String title, String desc, boolean def) {
        LinearLayout row = glassCard();
        LinearLayout col = new LinearLayout(this);
        col.setOrientation(LinearLayout.VERTICAL);
        col.addView(label(title, 15, text, true));
        col.addView(label(desc, 12, muted, false));
        row.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
        Switch sw = new Switch(this);
        sw.setChecked(prefs.getBoolean(key, def));
        sw.setOnCheckedChangeListener((b, checked) -> prefs.edit().putBoolean(key, checked).apply());
        row.addView(sw);
        row.setOnClickListener(v -> sw.setChecked(!sw.isChecked()));
        root.addView(row, margin());
    }

    private void slider(String title, String key, int min, int max, int def, String suffix) {
        LinearLayout card = glassCard();
        card.setOrientation(LinearLayout.VERTICAL);
        TextView name = label(title, 15, text, true);
        card.addView(name);
        SeekBar seek = new SeekBar(this);
        seek.setMax(max - min);
        seek.setProgress(prefs.getInt(key, def) - min);
        TextView value = label((seek.getProgress() + min) + suffix, 12, muted, false);
        card.addView(value);
        card.addView(seek);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            public void onProgressChanged(SeekBar b, int p, boolean u) {
                int n = p + min; value.setText(n + suffix);
                if (u) prefs.edit().putInt(key, n).apply();
            }
            public void onStartTrackingTouch(SeekBar b) {}
            public void onStopTrackingTouch(SeekBar b) {}
        });
        root.addView(card, margin());
    }

    private void choice(String title, int[] colors) {
        LinearLayout card = glassCard();
        card.setOrientation(LinearLayout.VERTICAL);
        card.addView(label(title, 15, text, true));
        LinearLayout choices = new LinearLayout(this);
        choices.setGravity(Gravity.CENTER_VERTICAL);
        for (int color : colors) {
            View dot = new View(this);
            GradientDrawable d = new GradientDrawable(); d.setColor(color); d.setShape(1);
            d.setStroke(dp(2), color == accent ? text : 0x44FFFFFF);
            dot.setBackground(d);
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(dp(34), dp(34));
            p.setMargins(dp(5), dp(12), dp(5), dp(2));
            dot.setOnClickListener(v -> {
                accent = color; prefs.edit().putInt("lg_accent", color).apply(); recreate();
            });
            choices.addView(dot, p);
        }
        card.addView(choices);
        root.addView(card, margin());
    }

    private void previewCard() {
        LinearLayout card = glassCard();
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(18), dp(17), dp(18), dp(17));
        card.addView(label("Сообщение", 12, muted, true));
        TextView bubble = label("Привет! Это предпросмотр Liquid Glass ✨", 15, text, false);
        bubble.setPadding(dp(14), dp(12), dp(14), dp(12));
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{withAlpha(accent, 0x55), withAlpha(accent, 0x22), 0x22FFFFFF});
        bg.setCornerRadius(dp(prefs.getInt("lg_radius", 26)));
        bg.setStroke(dp(1), stroke);
        bubble.setBackground(bg);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-2, -2);
        p.topMargin = dp(8);
        card.addView(bubble, p);
        root.addView(card, margin());
        if (prefs.getBoolean("lg_motion", true)) {
            card.setAlpha(0.65f);
            card.animate().alpha(1f).setDuration(650).setInterpolator(new DecelerateInterpolator()).start();
        }
    }

    private void action(String title, String desc, Runnable run) {
        LinearLayout card = glassCard();
        card.setOrientation(LinearLayout.VERTICAL);
        card.addView(label(title, 15, text, true));
        card.addView(label(desc, 12, muted, false));
        card.setOnClickListener(v -> run.run());
        root.addView(card, margin());
    }

    private LinearLayout glassCard() {
        LinearLayout card = new LinearLayout(this);
        card.setGravity(Gravity.CENTER_VERTICAL);
        card.setPadding(dp(15), dp(13), dp(13), dp(13));
        int a = prefs.getBoolean("lg_enabled", true) ? 0x35 : 0x12;
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                dark ? new int[]{0x33FFFFFF, 0x18FFFFFF, 0x22A9A5FF}
                     : new int[]{0xCCFFFFFF, 0x88FFFFFF, 0x55DCE4FF});
        bg.setCornerRadius(dp(prefs.getInt("lg_radius", 26)));
        bg.setStroke(dp(1), dark ? 0x66FFFFFF : 0xBFFFFFFF);
        card.setBackground(bg);
        card.setElevation(dp(3));
        return card;
    }

    private LinearLayout.LayoutParams margin() {
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1, -2);
        p.setMargins(0, dp(4), 0, dp(5));
        return p;
    }

    private TextView label(String value, int size, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(value); t.setTextSize(size); t.setTextColor(color);
        if (bold) t.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        return t;
    }

    private int dp(float v) { return (int)(v * getResources().getDisplayMetrics().density + 0.5f); }
    private int withAlpha(int color, int alpha) { return (color & 0x00FFFFFF) | (alpha << 24); }
}
JAVA
python3 - <<'PY'
p = "$ROOT/TelegyouSettingsActivity.java"
PY
echo "Liquid Glass customization screen installed"
