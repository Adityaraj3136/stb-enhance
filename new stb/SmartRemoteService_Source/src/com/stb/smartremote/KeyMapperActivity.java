package com.stb.smartremote;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class KeyMapperActivity extends Activity {

    private LinearLayout listContainer;
    private TextView statusBanner;

    private static final class AppEntry {
        final String label;
        final String packageName;

        AppEntry(String label, String packageName) {
            this.label = label;
            this.packageName = packageName;
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        ensureServiceRunning();
        buildUi();
        refreshKeyList("Loaded current key mappings.");
    }

    @Override
    protected void onResume() {
        super.onResume();
        refreshKeyList(null);
    }

    private void ensureServiceRunning() {
        try {
            Intent svc = new Intent(this, RemoteKeyService.class);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(svc);
            } else {
                startService(svc);
            }
        } catch (Throwable ignored) {}
    }

    private int dp(int v) {
        return Math.round(v * getResources().getDisplayMetrics().density);
    }

    private GradientDrawable makeCardBg(int fillColor, int strokeColor, int strokeWidthDp) {
        GradientDrawable gd = new GradientDrawable();
        gd.setColor(fillColor);
        gd.setCornerRadius(dp(10));
        if (strokeWidthDp > 0) {
            gd.setStroke(dp(strokeWidthDp), strokeColor);
        }
        return gd;
    }

    private void applyTvFocusStyle(final View view, final int normalFill, final int focusFill) {
        view.setFocusable(true);
        view.setFocusableInTouchMode(true);
        view.setBackground(makeCardBg(normalFill, Color.parseColor("#2A3245"), 1));
        view.setOnFocusChangeListener(new View.OnFocusChangeListener() {
            @Override
            public void onFocusChange(View v, boolean hasFocus) {
                if (hasFocus) {
                    v.setBackground(makeCardBg(focusFill, Color.parseColor("#64B5F6"), 2));
                } else {
                    v.setBackground(makeCardBg(normalFill, Color.parseColor("#2A3245"), 1));
                }
            }
        });
    }

    private void buildUi() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#0D1117"));
        root.setPadding(dp(36), dp(24), dp(36), dp(24));

        // Header
        TextView title = new TextView(this);
        title.setText("Remote Key Mapper");
        title.setTextColor(Color.WHITE);
        title.setTextSize(26);
        title.setTypeface(null, Typeface.BOLD);
        root.addView(title);

        TextView subtitle = new TextView(this);
        subtitle.setText("Customize Jio STB remote shortcut keys (Hotstar, Netflix, JioCinema, YouTube, etc.)  |  Created by Sparky");
        subtitle.setTextColor(Color.parseColor("#9BA3B4"));
        subtitle.setTextSize(14);
        subtitle.setPadding(0, dp(4), 0, dp(14));
        root.addView(subtitle);

        // Action Bar
        LinearLayout actionRow = new LinearLayout(this);
        actionRow.setOrientation(LinearLayout.HORIZONTAL);
        actionRow.setGravity(Gravity.CENTER_VERTICAL);
        actionRow.setPadding(0, 0, 0, dp(14));

        Button btnRefresh = new Button(this);
        btnRefresh.setText("Fetch Current Settings");
        btnRefresh.setTextColor(Color.WHITE);
        btnRefresh.setTextSize(14);
        btnRefresh.setPadding(dp(18), dp(10), dp(18), dp(10));
        applyTvFocusStyle(btnRefresh, Color.parseColor("#1E3A5F"), Color.parseColor("#2563EB"));
        btnRefresh.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                refreshKeyList("Fetched latest key mappings from device.");
                Toast.makeText(KeyMapperActivity.this, "Current settings refreshed", Toast.LENGTH_SHORT).show();
            }
        });
        LinearLayout.LayoutParams lpRefresh = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lpRefresh.rightMargin = dp(12);
        actionRow.addView(btnRefresh, lpRefresh);

        Button btnResetAll = new Button(this);
        btnResetAll.setText("Reset All to Defaults");
        btnResetAll.setTextColor(Color.WHITE);
        btnResetAll.setTextSize(14);
        btnResetAll.setPadding(dp(18), dp(10), dp(18), dp(10));
        applyTvFocusStyle(btnResetAll, Color.parseColor("#4A1E24"), Color.parseColor("#B91C1C"));
        btnResetAll.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                confirmResetAll();
            }
        });
        actionRow.addView(btnResetAll);

        statusBanner = new TextView(this);
        statusBanner.setTextColor(Color.parseColor("#4ADE80"));
        statusBanner.setTextSize(13);
        statusBanner.setPadding(dp(16), 0, 0, 0);
        actionRow.addView(statusBanner);

        root.addView(actionRow);

        // Scrollable Key List
        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        listContainer = new LinearLayout(this);
        listContainer.setOrientation(LinearLayout.VERTICAL);
        scroll.addView(listContainer);

        LinearLayout.LayoutParams scrollLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1.0f);
        root.addView(scroll, scrollLp);

        setContentView(root);
    }

    private void refreshKeyList(String bannerMsg) {
        if (bannerMsg != null && statusBanner != null) {
            statusBanner.setText(bannerMsg);
        }
        listContainer.removeAllViews();

        for (final KeyMapStore.KeyDef def : KeyMapStore.KEYS) {
            String currentPkg = KeyMapStore.getMappedPackage(this, def);
            boolean isCustom = KeyMapStore.isCustom(this, def);
            String appLabel = KeyMapStore.resolveAppLabel(this, currentPkg);

            LinearLayout card = new LinearLayout(this);
            card.setOrientation(LinearLayout.HORIZONTAL);
            card.setGravity(Gravity.CENTER_VERTICAL);
            card.setPadding(dp(18), dp(14), dp(18), dp(14));
            applyTvFocusStyle(card, Color.parseColor("#161B22"), Color.parseColor("#1F2937"));

            LinearLayout left = new LinearLayout(this);
            left.setOrientation(LinearLayout.VERTICAL);
            LinearLayout.LayoutParams leftLp = new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1.0f);

            TextView tvTitle = new TextView(this);
            tvTitle.setText(def.buttonTitle);
            tvTitle.setTextColor(Color.WHITE);
            tvTitle.setTextSize(17);
            tvTitle.setTypeface(null, Typeface.BOLD);
            left.addView(tvTitle);

            TextView tvHint = new TextView(this);
            tvHint.setText(def.keyHint);
            tvHint.setTextColor(Color.parseColor("#7D8590"));
            tvHint.setTextSize(12);
            left.addView(tvHint);

            card.addView(left, leftLp);

            LinearLayout right = new LinearLayout(this);
            right.setOrientation(LinearLayout.VERTICAL);
            right.setGravity(Gravity.END);

            TextView tvMapped = new TextView(this);
            tvMapped.setText(appLabel + (isCustom ? "  [Custom]" : "  [Default]"));
            tvMapped.setTextColor(isCustom ? Color.parseColor("#60A5FA") : Color.parseColor("#4ADE80"));
            tvMapped.setTextSize(15);
            tvMapped.setTypeface(null, Typeface.BOLD);
            right.addView(tvMapped);

            TextView tvPkg = new TextView(this);
            tvPkg.setText(KeyMapStore.DISABLED_VALUE.equals(currentPkg) ? "Disabled" : currentPkg);
            tvPkg.setTextColor(Color.parseColor("#9BA3B4"));
            tvPkg.setTextSize(12);
            right.addView(tvPkg);

            card.addView(right);

            card.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    showAppPickerForKey(def);
                }
            });

            LinearLayout.LayoutParams cardLp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            cardLp.bottomMargin = dp(10);
            listContainer.addView(card, cardLp);
        }
    }

    private List<AppEntry> getInstalledLaunchableApps() {
        PackageManager pm = getPackageManager();
        Map<String, AppEntry> map = new LinkedHashMap<String, AppEntry>();

        String[] categories = new String[] {
            Intent.CATEGORY_LEANBACK_LAUNCHER,
            Intent.CATEGORY_LAUNCHER
        };
        for (String cat : categories) {
            Intent q = new Intent(Intent.ACTION_MAIN);
            q.addCategory(cat);
            List<ResolveInfo> list = pm.queryIntentActivities(q, 0);
            if (list != null) {
                for (ResolveInfo ri : list) {
                    if (ri.activityInfo == null) continue;
                    String pkg = ri.activityInfo.packageName;
                    if (getPackageName().equals(pkg)) continue;
                    if (!map.containsKey(pkg)) {
                        CharSequence lbl = ri.loadLabel(pm);
                        String label = (lbl != null && lbl.length() > 0) ? lbl.toString() : pkg;
                        map.put(pkg, new AppEntry(label, pkg));
                    }
                }
            }
        }

        List<AppEntry> entries = new ArrayList<AppEntry>(map.values());
        Collections.sort(entries, new Comparator<AppEntry>() {
            @Override
            public int compare(AppEntry a, AppEntry b) {
                return a.label.compareToIgnoreCase(b.label);
            }
        });
        return entries;
    }

    private void showAppPickerForKey(final KeyMapStore.KeyDef def) {
        final List<AppEntry> apps = getInstalledLaunchableApps();
        final List<String> displayItems = new ArrayList<String>();
        final List<String> targetPackages = new ArrayList<String>();

        displayItems.add("Reset to Default (" + def.defaultLabel + ")");
        targetPackages.add(null);

        displayItems.add("Disabled (Do Nothing)");
        targetPackages.add(KeyMapStore.DISABLED_VALUE);

        for (AppEntry app : apps) {
            displayItems.add(app.label + "  (" + app.packageName + ")");
            targetPackages.add(app.packageName);
        }

        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle("Map '" + def.buttonTitle + "' to:");
        builder.setItems(displayItems.toArray(new String[0]), new DialogInterface.OnClickListener() {
            @Override
            public void onClick(DialogInterface dialog, int which) {
                String chosenPkg = targetPackages.get(which);
                KeyMapStore.setMappedPackage(KeyMapperActivity.this, def.prefKey, chosenPkg);
                String msg = "Updated " + def.buttonTitle + " -> " + displayItems.get(which);
                refreshKeyList(msg);
                Toast.makeText(KeyMapperActivity.this, msg, Toast.LENGTH_SHORT).show();
            }
        });
        builder.setNegativeButton("Cancel", null);
        builder.show();
    }

    private void confirmResetAll() {
        new AlertDialog.Builder(this)
            .setTitle("Reset All Key Mappings")
            .setMessage("Restore all remote shortcut buttons back to their default apps?")
            .setPositiveButton("Reset", new DialogInterface.OnClickListener() {
                @Override
                public void onClick(DialogInterface dialog, int which) {
                    KeyMapStore.resetAll(KeyMapperActivity.this);
                    refreshKeyList("All key mappings reset to defaults.");
                    Toast.makeText(KeyMapperActivity.this, "Reset to defaults", Toast.LENGTH_SHORT).show();
                }
            })
            .setNegativeButton("Cancel", null)
            .show();
    }
}
