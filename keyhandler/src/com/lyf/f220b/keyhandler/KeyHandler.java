/*
 * Copyright (C) 2016 The CyanogenMod Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package com.lyf.f220b.keyhandler;

import android.content.Context;
import android.content.Intent;
import android.hardware.input.InputManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.PowerManager;
import android.os.RemoteException;
import android.os.ServiceManager;
import android.os.SystemClock;
import android.os.Vibrator;
import android.provider.MediaStore;
import android.util.Log;
import android.view.IWindowManager;
import android.view.InputDevice;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;

import com.android.internal.os.DeviceKeyHandler;
import com.android.internal.statusbar.IStatusBarService;

import java.util.HashMap;

public class KeyHandler implements DeviceKeyHandler {
    private static final String TAG = "F220BKeyHandler";

    private static final int SCANCODE_SOFT_LEFT = 139;
    private static final int SCANCODE_BACK      = 158;
    private static final int SCANCODE_OK        = 352;
    private static final int SCANCODE_CALL      = 231;

    private static final long LONG_PRESS_MS = 450L;
    private static final long DOUBLE_TAP_MS = 250L;
    private static final long HAPTIC_MS     = 25L;

    private final Context mContext;
    private final PowerManager mPowerManager;
    private final Vibrator mVibrator;
    private final Handler mHandler;

    private final HashMap<Integer, Long> mLastDownTime = new HashMap<>();
    private final HashMap<Integer, Boolean> mLongPressFired = new HashMap<>();
    private final HashMap<Integer, Runnable> mLongPressRunnables = new HashMap<>();

    private boolean mSoftLeftWaitingSecondTap = false;
    private boolean mSoftLeftDoubleTapConsumed = false;
    private final Runnable mSoftLeftSingleTapRunnable = new Runnable() {
        @Override
        public void run() {
            mSoftLeftWaitingSecondTap = false;
            injectKey(KeyEvent.KEYCODE_HOME);
        }
    };

    public KeyHandler(Context context) {
        mContext = context;
        mPowerManager = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
        mVibrator = (Vibrator) context.getSystemService(Context.VIBRATOR_SERVICE);

        HandlerThread thread = new HandlerThread("F220BKeyHandlerThread");
        thread.start();
        mHandler = new Handler(thread.getLooper());
    }

    private static boolean isHandledScancode(int scancode) {
        switch (scancode) {
            case SCANCODE_SOFT_LEFT:
            case SCANCODE_BACK:
            case SCANCODE_OK:
            case SCANCODE_CALL:
                return true;
            default:
                return false;
        }
    }

    @Override
    public boolean handleKeyEvent(KeyEvent event) {
        final int scanCode = event.getScanCode();
        if (scanCode == 0 || event.getDeviceId() == KeyCharacterMap.VIRTUAL_KEYBOARD) {
            return false;
        }
        if (!isHandledScancode(scanCode)) {
            return false;
        }
        if (mPowerManager != null && !mPowerManager.isInteractive()) {
            return false;
        }

        final int action = event.getAction();
        final long downTime = event.getDownTime();
        final boolean locked = isKeyguardLocked();
        final boolean secure = isKeyguardSecure();

        if (locked && secure) {
            return false;
        }

        if (action == KeyEvent.ACTION_DOWN) {
            if (event.getRepeatCount() > 0) {
                return true;
            }
            Long prev = mLastDownTime.get(scanCode);
            if (prev != null && prev == downTime) {
                return true;
            }
            mLastDownTime.put(scanCode, downTime);
            mLongPressFired.put(scanCode, false);

            if (!locked && scanCode == SCANCODE_SOFT_LEFT) {
                if (mSoftLeftWaitingSecondTap) {
                    mHandler.removeCallbacks(mSoftLeftSingleTapRunnable);
                    mSoftLeftWaitingSecondTap = false;
                    mSoftLeftDoubleTapConsumed = true;
                    vibrate();
                    expandSettingsPanel();
                    return true;
                }
                mSoftLeftDoubleTapConsumed = false;
            }

            scheduleLongPress(scanCode, locked);
            return true;
        }

        if (action == KeyEvent.ACTION_UP) {
            cancelLongPress(scanCode);
            boolean longFired = Boolean.TRUE.equals(mLongPressFired.get(scanCode));
            mLongPressFired.put(scanCode, false);

            if (longFired || event.isCanceled()) {
                return true;
            }

            if (locked) {
                if (scanCode == SCANCODE_OK) {
                    vibrate();
                    dismissKeyguard();
                }
                return true;
            }

            if (scanCode == SCANCODE_SOFT_LEFT) {
                if (mSoftLeftDoubleTapConsumed) {
                    mSoftLeftDoubleTapConsumed = false;
                    return true;
                }
                mSoftLeftWaitingSecondTap = true;
                mHandler.postDelayed(mSoftLeftSingleTapRunnable, DOUBLE_TAP_MS);
                return true;
            }

            handleShortPress(scanCode);
            return true;
        }

        return false;
    }

    private void handleShortPress(int scanCode) {
        switch (scanCode) {
            case SCANCODE_BACK:
                injectKey(KeyEvent.KEYCODE_BACK);
                break;
            case SCANCODE_OK:
                injectKey(KeyEvent.KEYCODE_DPAD_CENTER);
                break;
            case SCANCODE_CALL:
                injectKey(KeyEvent.KEYCODE_CALL);
                break;
        }
    }

    private void scheduleLongPress(final int scanCode, final boolean locked) {
        cancelLongPress(scanCode);
        Runnable r = new Runnable() {
            @Override
            public void run() {
                mLongPressFired.put(scanCode, true);
                if (locked) {
                    switch (scanCode) {
                        case SCANCODE_OK:
                            vibrate();
                            dismissKeyguard();
                            break;
                        case SCANCODE_CALL:
                            vibrate();
                            dismissKeyguard();
                            launchCamera();
                            break;
                    }
                    return;
                }
                switch (scanCode) {
                    case SCANCODE_SOFT_LEFT:
                        vibrate();
                        expandNotificationsPanel();
                        break;
                    case SCANCODE_BACK:
                        vibrate();
                        injectKey(KeyEvent.KEYCODE_APP_SWITCH);
                        break;
                    case SCANCODE_OK:
                        vibrate();
                        injectKey(KeyEvent.KEYCODE_MENU);
                        break;
                    case SCANCODE_CALL:
                        vibrate();
                        launchCamera();
                        break;
                }
            }
        };
        mLongPressRunnables.put(scanCode, r);
        mHandler.postDelayed(r, LONG_PRESS_MS);
    }

    private void cancelLongPress(int scanCode) {
        Runnable r = mLongPressRunnables.remove(scanCode);
        if (r != null) {
            mHandler.removeCallbacks(r);
        }
    }

    private void injectKey(int keyCode) {
        final long now = SystemClock.uptimeMillis();
        final InputManager im = InputManager.getInstance();
        KeyEvent down = new KeyEvent(now, now, KeyEvent.ACTION_DOWN, keyCode, 0,
                0, KeyCharacterMap.VIRTUAL_KEYBOARD, 0, KeyEvent.FLAG_FROM_SYSTEM,
                InputDevice.SOURCE_KEYBOARD);
        KeyEvent up = new KeyEvent(now, now, KeyEvent.ACTION_UP, keyCode, 0,
                0, KeyCharacterMap.VIRTUAL_KEYBOARD, 0, KeyEvent.FLAG_FROM_SYSTEM,
                InputDevice.SOURCE_KEYBOARD);
        im.injectInputEvent(down, InputManager.INJECT_INPUT_EVENT_MODE_ASYNC);
        im.injectInputEvent(up, InputManager.INJECT_INPUT_EVENT_MODE_ASYNC);
    }

    private void expandNotificationsPanel() {
        IStatusBarService statusBar = IStatusBarService.Stub.asInterface(
                ServiceManager.getService("statusbar"));
        if (statusBar != null) {
            try {
                statusBar.expandNotificationsPanel();
            } catch (RemoteException e) {
                Log.w(TAG, "expandNotificationsPanel failed", e);
            }
        }
    }

    private void expandSettingsPanel() {
        IStatusBarService statusBar = IStatusBarService.Stub.asInterface(
                ServiceManager.getService("statusbar"));
        if (statusBar != null) {
            try {
                statusBar.expandSettingsPanel();
            } catch (RemoteException e) {
                Log.w(TAG, "expandSettingsPanel failed", e);
            }
        }
    }

    private void launchCamera() {
        try {
            Intent intent = new Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            mContext.startActivity(intent);
        } catch (Exception e) {
            Log.w(TAG, "Failed to launch camera", e);
        }
    }

    private boolean isKeyguardLocked() {
        try {
            IWindowManager wm = IWindowManager.Stub.asInterface(
                    ServiceManager.getService(Context.WINDOW_SERVICE));
            return wm != null && wm.isKeyguardLocked();
        } catch (RemoteException e) {
            return false;
        }
    }

    private boolean isKeyguardSecure() {
        try {
            IWindowManager wm = IWindowManager.Stub.asInterface(
                    ServiceManager.getService(Context.WINDOW_SERVICE));
            return wm != null && wm.isKeyguardSecure();
        } catch (RemoteException e) {
            return false;
        }
    }

    private void dismissKeyguard() {
        IWindowManager wm = IWindowManager.Stub.asInterface(
                ServiceManager.getService(Context.WINDOW_SERVICE));
        if (wm != null) {
            try {
                wm.dismissKeyguard();
            } catch (RemoteException e) {
                Log.w(TAG, "dismissKeyguard failed", e);
            }
        }
    }

    private void vibrate() {
        if (mVibrator != null && mVibrator.hasVibrator()) {
            mVibrator.vibrate(HAPTIC_MS);
        }
    }
}
