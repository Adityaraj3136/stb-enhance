package com.adguard.dnstoggle;

import android.app.Activity;
import android.os.Bundle;
import android.provider.Settings;
import android.view.KeyEvent;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

public class MainActivity extends Activity {
    private TextView tvStatusTitle;
    private TextView tvStatusDesc;
    private TextView tvStatusHostname;
    private TextView tvStatusLock;

    private LinearLayout cardAdguardStd;
    private LinearLayout cardAdguardFam;
    private LinearLayout cardQuad9;
    private LinearLayout cardCloudflareStd;
    private LinearLayout cardCloudflareSec;
    private LinearLayout cardGoogle;
    private LinearLayout cardAutomatic;
    private LinearLayout cardDisable;

    private TextView badgeAdguardStd;
    private TextView badgeAdguardFam;
    private TextView badgeQuad9;
    private TextView badgeCloudflareStd;
    private TextView badgeCloudflareSec;
    private TextView badgeGoogle;
    private TextView badgeAutomatic;
    private TextView badgeDisable;

    public static final String ADGUARD_STD = "dns.adguard-dns.com";
    public static final String ADGUARD_FAM = "family.adguard-dns.com";
    public static final String CLOUDFLARE_STD = "one.one.one.one";
    public static final String CLOUDFLARE_SEC = "security.cloudflare-dns.com";
    public static final String GOOGLE_DNS = "dns.google";
    public static final String QUAD9_DNS = "dns.quad9.net";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        tvStatusTitle = (TextView) findViewById(R.id.tv_status_title);
        tvStatusDesc = (TextView) findViewById(R.id.tv_status_desc);
        tvStatusHostname = (TextView) findViewById(R.id.tv_status_hostname);
        tvStatusLock = (TextView) findViewById(R.id.tv_status_lock);

        cardAdguardStd = (LinearLayout) findViewById(R.id.card_adguard_std);
        cardAdguardFam = (LinearLayout) findViewById(R.id.card_adguard_fam);
        cardQuad9 = (LinearLayout) findViewById(R.id.card_quad9);
        cardCloudflareStd = (LinearLayout) findViewById(R.id.card_cloudflare_std);
        cardCloudflareSec = (LinearLayout) findViewById(R.id.card_cloudflare_sec);
        cardGoogle = (LinearLayout) findViewById(R.id.card_google);
        cardAutomatic = (LinearLayout) findViewById(R.id.card_automatic);
        cardDisable = (LinearLayout) findViewById(R.id.card_disable);

        badgeAdguardStd = (TextView) findViewById(R.id.badge_adguard_std);
        badgeAdguardFam = (TextView) findViewById(R.id.badge_adguard_fam);
        badgeQuad9 = (TextView) findViewById(R.id.badge_quad9);
        badgeCloudflareStd = (TextView) findViewById(R.id.badge_cloudflare_std);
        badgeCloudflareSec = (TextView) findViewById(R.id.badge_cloudflare_sec);
        badgeGoogle = (TextView) findViewById(R.id.badge_google);
        badgeAutomatic = (TextView) findViewById(R.id.badge_automatic);
        badgeDisable = (TextView) findViewById(R.id.badge_disable);

        setupCard(cardAdguardStd, "hostname", ADGUARD_STD, "AdGuard Standard DNS Enabled!");
        setupCard(cardAdguardFam, "hostname", ADGUARD_FAM, "AdGuard Family DNS Enabled!");
        setupCard(cardQuad9, "hostname", QUAD9_DNS, "Quad9 Threat Defense Enabled!");
        setupCard(cardCloudflareStd, "hostname", CLOUDFLARE_STD, "Cloudflare 1.1.1.1 Enabled!");
        setupCard(cardCloudflareSec, "hostname", CLOUDFLARE_SEC, "Cloudflare Security Enabled!");
        setupCard(cardGoogle, "hostname", GOOGLE_DNS, "Google Public DNS Enabled!");
        setupCard(cardAutomatic, "opportunistic", "", "Automatic Opportunistic DoT Enabled!");
        setupCard(cardDisable, "off", "", "Private DNS Disabled (Default ISP active)");

        updateStatus(true);
    }

    private void setupCard(final View card, final String mode, final String specifier, final String toastMsg) {
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                setDns(mode, specifier, toastMsg);
            }
        });

        card.setOnKeyListener(new View.OnKeyListener() {
            @Override
            public boolean onKey(View v, int keyCode, KeyEvent event) {
                if (event.getAction() == KeyEvent.ACTION_DOWN &&
                    (keyCode == KeyEvent.KEYCODE_DPAD_CENTER || keyCode == KeyEvent.KEYCODE_ENTER)) {
                    card.performClick();
                    return true;
                }
                return false;
            }
        });
    }

    @Override
    protected void onResume() {
        super.onResume();
        updateStatus(false);
    }

    private void updateStatus(boolean requestInitialFocus) {
        try {
            String mode = Settings.Global.getString(getContentResolver(), "private_dns_mode");
            String specifier = Settings.Global.getString(getContentResolver(), "private_dns_specifier");
            if (specifier == null) {
                specifier = "";
            }

            badgeAdguardStd.setVisibility(View.GONE);
            badgeAdguardFam.setVisibility(View.GONE);
            badgeQuad9.setVisibility(View.GONE);
            badgeCloudflareStd.setVisibility(View.GONE);
            badgeCloudflareSec.setVisibility(View.GONE);
            badgeGoogle.setVisibility(View.GONE);
            badgeAutomatic.setVisibility(View.GONE);
            badgeDisable.setVisibility(View.GONE);

            View activeCard = cardAdguardStd;

            if ("hostname".equalsIgnoreCase(mode) && specifier.length() > 0) {
                tvStatusLock.setText("[TLS Encrypted • Port 853]");
                tvStatusLock.setTextColor(0xFF38BDF8);

                if (specifier.equalsIgnoreCase(ADGUARD_STD)) {
                    tvStatusTitle.setText("ACTIVE \u2022 ADGUARD STANDARD");
                    tvStatusTitle.setTextColor(0xFF22C55E); // Emerald
                    tvStatusDesc.setText("Blocks ads, trackers, video telemetry and known phishing domains system-wide.");
                    tvStatusHostname.setText(specifier);
                    badgeAdguardStd.setVisibility(View.VISIBLE);
                    activeCard = cardAdguardStd;
                } else if (specifier.equalsIgnoreCase(ADGUARD_FAM)) {
                    tvStatusTitle.setText("ACTIVE \u2022 ADGUARD FAMILY");
                    tvStatusTitle.setTextColor(0xFFA855F7); // Purple
                    tvStatusDesc.setText("Blocks ads, adult websites & enforces SafeSearch on Google, Bing & YouTube.");
                    tvStatusHostname.setText(specifier);
                    badgeAdguardFam.setVisibility(View.VISIBLE);
                    activeCard = cardAdguardFam;
                } else if (specifier.equalsIgnoreCase(CLOUDFLARE_STD)) {
                    tvStatusTitle.setText("ACTIVE \u2022 CLOUDFLARE 1.1.1.1");
                    tvStatusTitle.setTextColor(0xFFF97316); // Orange
                    tvStatusDesc.setText("Internet's fastest DNS resolver. 100% privacy-first, zero logs, raw speed.");
                    tvStatusHostname.setText(specifier);
                    badgeCloudflareStd.setVisibility(View.VISIBLE);
                    activeCard = cardCloudflareStd;
                } else if (specifier.equalsIgnoreCase(CLOUDFLARE_SEC)) {
                    tvStatusTitle.setText("ACTIVE \u2022 CLOUDFLARE SECURITY");
                    tvStatusTitle.setTextColor(0xFF06B6D4); // Cyan
                    tvStatusDesc.setText("Cloudflare 1.1.1.2 Anycast speed + automatic malware and phishing protection.");
                    tvStatusHostname.setText(specifier);
                    badgeCloudflareSec.setVisibility(View.VISIBLE);
                    activeCard = cardCloudflareSec;
                } else if (specifier.equalsIgnoreCase(GOOGLE_DNS)) {
                    tvStatusTitle.setText("ACTIVE \u2022 GOOGLE PUBLIC DNS");
                    tvStatusTitle.setTextColor(0xFF3B82F6); // Blue
                    tvStatusDesc.setText("Google global Anycast infrastructure. High throughput, low latency & reliability.");
                    tvStatusHostname.setText(specifier);
                    badgeGoogle.setVisibility(View.VISIBLE);
                    activeCard = cardGoogle;
                } else if (specifier.equalsIgnoreCase(QUAD9_DNS)) {
                    tvStatusTitle.setText("ACTIVE \u2022 QUAD9 THREAT DEFENSE");
                    tvStatusTitle.setTextColor(0xFFF43F5E); // Rose
                    tvStatusDesc.setText("Swiss non-profit foundation. Blocks malware, botnets and ransomware attacks.");
                    tvStatusHostname.setText(specifier);
                    badgeQuad9.setVisibility(View.VISIBLE);
                    activeCard = cardQuad9;
                } else {
                    tvStatusTitle.setText("ACTIVE \u2022 CUSTOM PROVIDER");
                    tvStatusTitle.setTextColor(0xFF38BDF8);
                    tvStatusDesc.setText("Custom Private DNS encrypted via DNS-over-TLS (DoT).");
                    tvStatusHostname.setText(specifier);
                }
            } else if ("opportunistic".equalsIgnoreCase(mode)) {
                tvStatusTitle.setText("ACTIVE \u2022 AUTOMATIC (OPPORTUNISTIC)");
                tvStatusTitle.setTextColor(0xFFF59E0B); // Amber
                tvStatusDesc.setText("Using default network provider; upgrades to DoT encryption if router/ISP supports it.");
                tvStatusHostname.setText("Default Network DNS");
                tvStatusLock.setText("[Opportunistic TLS]");
                tvStatusLock.setTextColor(0xFFF59E0B);
                badgeAutomatic.setVisibility(View.VISIBLE);
                activeCard = cardAutomatic;
            } else {
                tvStatusTitle.setText("DISABLED \u2022 UNPROTECTED ISP DNS");
                tvStatusTitle.setTextColor(0xFFEF4444); // Red
                tvStatusDesc.setText("Private DNS is OFF. Using standard ISP/router DNS without ad blocking or encryption.");
                tvStatusHostname.setText("Standard Local DNS");
                tvStatusLock.setText("[Unencrypted UDP]");
                tvStatusLock.setTextColor(0xFFEF4444);
                badgeDisable.setVisibility(View.VISIBLE);
                activeCard = cardDisable;
            }

            if (requestInitialFocus && activeCard != null) {
                activeCard.requestFocus();
            }
        } catch (Exception e) {
            tvStatusTitle.setText("STATUS UNKNOWN");
            tvStatusDesc.setText("Error reading settings: " + e.getMessage());
        }
    }

    private void setDns(String mode, String specifier, String toastMsg) {
        try {
            Settings.Global.putString(getContentResolver(), "private_dns_mode", mode);
            if (specifier != null) {
                Settings.Global.putString(getContentResolver(), "private_dns_specifier", specifier);
            }
            updateStatus(false);
            Toast.makeText(this, toastMsg, Toast.LENGTH_SHORT).show();
        } catch (SecurityException e) {
            Toast.makeText(this, "Permission required! Grant WRITE_SECURE_SETTINGS via ADB.", Toast.LENGTH_LONG).show();
            tvStatusDesc.setText("Permission Required! Run this once via ADB:\nadb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS");
        } catch (Exception e) {
            Toast.makeText(this, "Error: " + e.getMessage(), Toast.LENGTH_SHORT).show();
        }
    }
}
