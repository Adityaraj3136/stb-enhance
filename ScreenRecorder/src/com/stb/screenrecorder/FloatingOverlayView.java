package com.stb.screenrecorder;

import android.content.Context;
import android.graphics.Color;
import android.graphics.PixelFormat;
import android.graphics.Typeface;
import android.os.Handler;
import android.os.Looper;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.TextView;

public class FloatingOverlayView {
    private Context mContext;
    private WindowManager mWindowManager;
    private View mRootView;
    private TextView mTimerText;
    private TextView mDotText;
    private View mPacerView;
    private boolean mPacerFlip = false;
    private boolean mIsAttached = false;
    private boolean mIsPaused = false;
    private int mOverlayMode = 0; // 0=Red Dot + Timer (Default), 1=Red Dot Only, 2=Disabled
    private String mAudioMode = "INT";
    private Handler mHandler = new Handler(Looper.getMainLooper());
    private boolean mBlink = false;
    private String mLastTimeStr = "00:00:00";

    private static final String TAG = "FloatingOverlayView";
    private float mDotAlpha = 1.0f;
    private boolean mDotAlphaDecreasing = true;
    private int mPacerTickCount = 0;

    private final Runnable mPacerRunnable = new Runnable() {
        @Override
        public void run() {
            if (!mIsAttached) return;
            if (!mIsPaused) {
                mPacerTickCount++;
                if (mPacerTickCount % 90 == 0) {
                    android.util.Log.d(TAG, "mPacerRunnable active, ticks=" + mPacerTickCount);
                }
                if (mDotAlphaDecreasing) {
                    mDotAlpha -= 0.05f;
                    if (mDotAlpha <= 0.35f) {
                        mDotAlpha = 0.35f;
                        mDotAlphaDecreasing = false;
                    }
                } else {
                    mDotAlpha += 0.05f;
                    if (mDotAlpha >= 1.0f) {
                        mDotAlpha = 1.0f;
                        mDotAlphaDecreasing = true;
                    }
                }
                if (mDotText != null) {
                    mDotText.setAlpha(mDotAlpha);
                }
            }
            mHandler.postDelayed(this, 33); // ~30 FPS continuous pacing to keep SurfaceFlinger compositing
        }
    };

    public FloatingOverlayView(Context context) {
        this.mContext = context;
        this.mWindowManager = (WindowManager) context.getSystemService(Context.WINDOW_SERVICE);
        initView();
    }

    private void initView() {
        LinearLayout layout = new LinearLayout(mContext);
        layout.setOrientation(LinearLayout.HORIZONTAL);
        layout.setGravity(Gravity.CENTER_VERTICAL);
        layout.setBackgroundResource(R.drawable.bg_overlay_pill);
        int padH = dp(12);
        int padV = dp(6);
        layout.setPadding(padH, padV, padH, padV);

        mDotText = new TextView(mContext);
        mDotText.setText("● ");
        mDotText.setTextColor(Color.parseColor("#FF1744"));
        mDotText.setTextSize(14f);
        mDotText.setTypeface(Typeface.DEFAULT_BOLD);
        layout.addView(mDotText);

        mTimerText = new TextView(mContext);
        mTimerText.setText("REC 00:00:00");
        mTimerText.setTextColor(Color.parseColor("#FF5252"));
        mTimerText.setTextSize(13f);
        mTimerText.setTypeface(Typeface.DEFAULT_BOLD);
        layout.addView(mTimerText);

        // 1x1 subpixel pacer view for constant 30 FPS SurfaceFlinger composition
        mPacerView = new View(mContext);
        mPacerView.setBackgroundColor(0x01FFFFFF);
        layout.addView(mPacerView, new LinearLayout.LayoutParams(1, 1));

        mRootView = layout;
    }

    public void setOverlayMode(int mode) {
        this.mOverlayMode = mode;
        if (mode == 2) {
            hide();
        } else {
            applyModeUI();
        }
    }

    public int getOverlayMode() {
        return mOverlayMode;
    }

    private void applyModeUI() {
        Runnable r = () -> {
            if (mOverlayMode == 1) {
                if (mTimerText != null) mTimerText.setVisibility(View.GONE);
                if (mDotText != null) mDotText.setText(mIsPaused ? "❚❚" : "●");
            } else {
                if (mTimerText != null) mTimerText.setVisibility(View.VISIBLE);
                if (mDotText != null) mDotText.setText(mIsPaused ? "❚❚ " : "● ");
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) {
            r.run();
        } else {
            mHandler.post(r);
        }
    }

    public void show() {
        android.util.Log.i(TAG, "show() requested. mOverlayMode=" + mOverlayMode + ", mIsAttached=" + mIsAttached);
        if (mOverlayMode == 2) return;
        if (mIsAttached) return;
        Runnable r = () -> {
            try {
                if (mIsAttached) return;
                WindowManager.LayoutParams params = new WindowManager.LayoutParams(
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.WRAP_CONTENT,
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE | 
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE | 
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN | 
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                    PixelFormat.TRANSLUCENT
                );
                params.gravity = Gravity.TOP | Gravity.END;
                params.x = dp(32);
                params.y = dp(24);

                applyModeUI();
                mWindowManager.addView(mRootView, params);
                mIsAttached = true;
                android.util.Log.i(TAG, "Overlay view attached successfully to WindowManager");
                mHandler.post(mPacerRunnable);
            } catch (Exception e) {
                android.util.Log.e(TAG, "Failed to attach overlay view", e);
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) {
            r.run();
        } else {
            mHandler.post(r);
        }
    }

    public void setAudioMode(String mode) {
        this.mAudioMode = mode;
        mHandler.post(() -> {
            if (!mIsPaused && mDotText != null && mTimerText != null) {
                boolean isMic = "MIC".equals(mAudioMode);
                int primaryColor = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF1744");
                int textColor = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF5252");
                mDotText.setTextColor(primaryColor);
                if (mOverlayMode == 0) {
                    mTimerText.setTextColor(textColor);
                    String micBadge = isMic ? " 🎙" : "";
                    mTimerText.setText("REC " + mLastTimeStr + micBadge);
                }
            }
        });
    }

    public void showToast(String message) {
        mHandler.post(() -> {
            try {
                android.widget.Toast.makeText(mContext, message, android.widget.Toast.LENGTH_SHORT).show();
            } catch (Exception ignored) {}
        });
    }

    public void updateTimer(String timeStr) {
        mLastTimeStr = timeStr;
        if (!mIsAttached) return;
        mHandler.post(() -> {
            boolean isMic = "MIC".equals(mAudioMode);
            int primaryColor = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF1744");
            int textColor   = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF5252");
            String micBadge = isMic ? " 🎙" : "";

            if (mIsPaused) {
                mDotText.setText(mOverlayMode == 1 ? "❚❚" : "❚❚ ");
                mDotText.setTextColor(Color.parseColor("#FFA000"));
                mDotText.setAlpha(1.0f);
                if (mOverlayMode == 0) {
                    mTimerText.setVisibility(View.VISIBLE);
                    mTimerText.setTextColor(Color.parseColor("#FFA000"));
                    mTimerText.setText("PAUSED " + mLastTimeStr);
                } else {
                    mTimerText.setVisibility(View.GONE);
                }
            } else {
                mDotText.setText(mOverlayMode == 1 ? "●" : "● ");
                mDotText.setTextColor(primaryColor);
                if (mOverlayMode == 0) {
                    mTimerText.setVisibility(View.VISIBLE);
                    mTimerText.setTextColor(textColor);
                    mTimerText.setText("REC " + mLastTimeStr + micBadge);
                } else {
                    mTimerText.setVisibility(View.GONE);
                }
            }
        });
    }

    public void setPaused(boolean paused) {
        mIsPaused = paused;
        if (mOverlayMode == 2) return;
        show();
        mHandler.post(() -> {
            boolean isMic = "MIC".equals(mAudioMode);
            int primaryColor = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF1744");
            int textColor = isMic ? Color.parseColor("#00E676") : Color.parseColor("#FF5252");
            String micBadge = isMic ? " 🎙" : "";

            if (paused) {
                mDotText.setText(mOverlayMode == 1 ? "❚❚" : "❚❚ ");
                mDotText.setTextColor(Color.parseColor("#FFA000"));
                mDotText.setAlpha(1.0f);
                if (mOverlayMode == 0) {
                    mTimerText.setVisibility(View.VISIBLE);
                    mTimerText.setTextColor(Color.parseColor("#FFA000"));
                    mTimerText.setText("PAUSED " + mLastTimeStr);
                } else {
                    mTimerText.setVisibility(View.GONE);
                }
            } else {
                mDotText.setText(mOverlayMode == 1 ? "●" : "● ");
                mDotText.setTextColor(primaryColor);
                if (mOverlayMode == 0) {
                    mTimerText.setVisibility(View.VISIBLE);
                    mTimerText.setTextColor(textColor);
                    mTimerText.setText("REC " + mLastTimeStr + micBadge);
                } else {
                    mTimerText.setVisibility(View.GONE);
                }
            }
        });
    }

    public void hide() {
        mHandler.removeCallbacks(mPacerRunnable);
        if (!mIsAttached) return;
        Runnable r = () -> {
            try {
                if (mIsAttached && mRootView != null) {
                    mWindowManager.removeView(mRootView);
                    mIsAttached = false;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        };
        if (Looper.myLooper() == Looper.getMainLooper()) {
            r.run();
        } else {
            mHandler.post(r);
        }
    }

    private int dp(int value) {
        float density = mContext.getResources().getDisplayMetrics().density;
        return (int) (value * density + 0.5f);
    }
}
