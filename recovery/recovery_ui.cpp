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

#include <linux/input.h>

#include "device.h"
#include "screen_ui.h"

/*
 * LYF F220B (MSM8909 / msm8905-qrd-skub) physical keypad codes:
 *   KEY_UP (103), KEY_DOWN (108), KEY_LEFT (105), KEY_RIGHT (106)
 *   KEY_OK (352, D-Pad Center), KEY_SEND (231, Call)
 *   KEY_MENU (139, Soft Left), KEY_BACK (158, Soft Right)
 *   KEY_POWER (116, Hangup/Power via qpnp_pon)
 *   Digits 0-9, *, # (ignored during menu navigation)
 */
class F220BRecoveryUI : public ScreenRecoveryUI {
  public:
    bool HasThreeButtons() override {
        return true;
    }
};

class F220BDevice : public Device {
  public:
    explicit F220BDevice(RecoveryUI* ui) : Device(ui) {}

    int HandleMenuKey(int key, int visible) override {
        if (!visible) {
            return kNoAction;
        }

        if (key & KEY_FLAG_ABS) {
            return key;
        }

        switch (key) {
            case KEY_DOWN:
            case KEY_RIGHT:
            case KEY_VOLUMEDOWN:
                return kHighlightDown;

            case KEY_UP:
            case KEY_LEFT:
            case KEY_VOLUMEUP:
                return kHighlightUp;

            case KEY_OK:
            case KEY_ENTER:
            case KEY_SEND:
            case KEY_POWER:
                return kInvokeItem;

            case KEY_BACK:
            case KEY_BACKSPACE:
                return kGoBack;

            case KEY_HOME:
            case KEY_HOMEPAGE:
                return kGoHome;

            case KEY_MENU:
                return kNoAction;

            default:
                // Ignore digit and symbol keys on the 4x5 matrix keypad.
                return kNoAction;
        }
    }
};

Device* make_device() {
    return new F220BDevice(new F220BRecoveryUI);
}
