// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QtGlobal>
#include <kconfig_version.h>

/// Write a config object to disk now. KConfig 6.33 replaced sync() with syncNow().
template<typename Config>
void saveNow(Config &config)
{
#if KCONFIG_VERSION >= QT_VERSION_CHECK(6, 33, 0)
    config.syncNow();
#else
    config.sync();
#endif
}
