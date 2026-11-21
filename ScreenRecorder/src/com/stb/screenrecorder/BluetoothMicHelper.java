package com.stb.screenrecorder;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothHeadset;
import android.bluetooth.BluetoothA2dp;
import android.bluetooth.BluetoothProfile;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import java.util.List;

public class BluetoothMicHelper {
    private static final String TAG = "BluetoothMicHelper";

    public enum MicSupportState {
        NO_DEVICE_CONNECTED,
        MIC_SUPPORTED,       // e.g. Earbuds / Headset connected to HFP
        NO_MIC_SUPPORTED     // e.g. Soundbar / Speaker connected to A2DP only
    }

    public static class BtDeviceMicInfo {
        public MicSupportState state;
        public String deviceName;
        public BluetoothDevice device;

        public BtDeviceMicInfo(MicSupportState state, String name, BluetoothDevice dev) {
            this.state = state;
            this.deviceName = name;
            this.device = dev;
        }
    }

    public interface BluetoothStateListener {
        void onBluetoothStateChanged(BtDeviceMicInfo info);
    }

    private final Context mContext;
    private final BluetoothAdapter mAdapter;
    private BluetoothHeadset mHeadsetProxy;
    private BluetoothA2dp mA2dpProxy;
    private BluetoothStateListener mListener;
    private final Handler mMainHandler = new Handler(Looper.getMainLooper());

    private final BluetoothProfile.ServiceListener mProfileListener = new BluetoothProfile.ServiceListener() {
        @Override
        public void onServiceConnected(int profile, BluetoothProfile proxy) {
            if (profile == BluetoothProfile.HEADSET) {
                mHeadsetProxy = (BluetoothHeadset) proxy;
                Log.d(TAG, "Bluetooth HEADSET profile proxy connected");
            } else if (profile == BluetoothProfile.A2DP) {
                mA2dpProxy = (BluetoothA2dp) proxy;
                Log.d(TAG, "Bluetooth A2DP profile proxy connected");
            }
            notifyListener();
        }

        @Override
        public void onServiceDisconnected(int profile) {
            if (profile == BluetoothProfile.HEADSET) {
                mHeadsetProxy = null;
                Log.d(TAG, "Bluetooth HEADSET profile proxy disconnected");
            } else if (profile == BluetoothProfile.A2DP) {
                mA2dpProxy = null;
                Log.d(TAG, "Bluetooth A2DP profile proxy disconnected");
            }
            notifyListener();
        }
    };

    private final BroadcastReceiver mBtReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (intent == null || intent.getAction() == null) return;
            String action = intent.getAction();
            Log.d(TAG, "Bluetooth intent received: " + action);
            mMainHandler.postDelayed(() -> notifyListener(), 600);
        }
    };

    public BluetoothMicHelper(Context context, BluetoothStateListener listener) {
        mContext = context.getApplicationContext();
        mListener = listener;
        mAdapter = BluetoothAdapter.getDefaultAdapter();

        if (mAdapter != null && mAdapter.isEnabled()) {
            try {
                mAdapter.getProfileProxy(mContext, mProfileListener, BluetoothProfile.HEADSET);
                mAdapter.getProfileProxy(mContext, mProfileListener, BluetoothProfile.A2DP);
            } catch (Exception e) {
                Log.w(TAG, "Error obtaining Bluetooth profile proxies", e);
            }

            IntentFilter filter = new IntentFilter();
            filter.addAction(BluetoothDevice.ACTION_ACL_CONNECTED);
            filter.addAction(BluetoothDevice.ACTION_ACL_DISCONNECTED);
            filter.addAction(BluetoothHeadset.ACTION_CONNECTION_STATE_CHANGED);
            filter.addAction(BluetoothA2dp.ACTION_CONNECTION_STATE_CHANGED);
            filter.addAction(BluetoothAdapter.ACTION_STATE_CHANGED);
            try {
                mContext.registerReceiver(mBtReceiver, filter);
            } catch (Exception e) {
                Log.w(TAG, "Error registering BT receiver", e);
            }
        }
    }

    public synchronized BtDeviceMicInfo getDeviceMicInfo() {
        if (mAdapter == null || !mAdapter.isEnabled()) {
            return new BtDeviceMicInfo(MicSupportState.NO_DEVICE_CONNECTED, "Bluetooth Disabled", null);
        }

        // 1. Check HEADSET profile (HFP/HSP) - these devices DEFINITELY support a microphone
        if (mHeadsetProxy != null) {
            try {
                List<BluetoothDevice> connectedHfp = mHeadsetProxy.getConnectedDevices();
                if (connectedHfp != null && !connectedHfp.isEmpty()) {
                    BluetoothDevice dev = connectedHfp.get(0);
                    String name = dev.getName();
                    if (name == null || name.isEmpty()) name = "Bluetooth Headset";
                    return new BtDeviceMicInfo(MicSupportState.MIC_SUPPORTED, name, dev);
                }
            } catch (Exception e) {
                Log.w(TAG, "Error inspecting HEADSET connected devices", e);
            }
        }

        // 2. Check A2DP profile - devices connected to A2DP but NOT HEADSET are speakers / soundbars (NO MIC!)
        if (mA2dpProxy != null) {
            try {
                List<BluetoothDevice> connectedA2dp = mA2dpProxy.getConnectedDevices();
                if (connectedA2dp != null && !connectedA2dp.isEmpty()) {
                    BluetoothDevice dev = connectedA2dp.get(0);
                    String name = dev.getName();
                    if (name == null || name.isEmpty()) name = "Bluetooth Audio Device";
                    return new BtDeviceMicInfo(MicSupportState.NO_MIC_SUPPORTED, name, dev);
                }
            } catch (Exception e) {
                Log.w(TAG, "Error inspecting A2DP connected devices", e);
            }
        }

        return new BtDeviceMicInfo(MicSupportState.NO_DEVICE_CONNECTED, "No Bluetooth Device", null);
    }

    private void notifyListener() {
        if (mListener != null) {
            BtDeviceMicInfo info = getDeviceMicInfo();
            mMainHandler.post(() -> {
                if (mListener != null) {
                    mListener.onBluetoothStateChanged(info);
                }
            });
        }
    }

    public void setListener(BluetoothStateListener listener) {
        mListener = listener;
        notifyListener();
    }

    public void close() {
        try {
            mContext.unregisterReceiver(mBtReceiver);
        } catch (Exception ignored) {}

        if (mAdapter != null) {
            if (mHeadsetProxy != null) {
                try { mAdapter.closeProfileProxy(BluetoothProfile.HEADSET, mHeadsetProxy); } catch (Exception ignored) {}
                mHeadsetProxy = null;
            }
            if (mA2dpProxy != null) {
                try { mAdapter.closeProfileProxy(BluetoothProfile.A2DP, mA2dpProxy); } catch (Exception ignored) {}
                mA2dpProxy = null;
            }
        }
        mListener = null;
    }
}
