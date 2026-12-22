// SPDX-FileCopyrightText: 2014-2019 Marco Martin <mart@kde.org>
// SPDX-FileCopyrightText: 2015-2021 Bhushan Shah <bshah@kde.org>
// SPDX-FileCopyrightText: 2021 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

let topFound = false
let bottomFound = false

for (let i in panels()) {
    print(panels()[i].type)
    if (panels()[i].type === "com.oniimediaworks.lilac.panel") {
        topFound = true;
    } else if (panels()[i].type === "com.oniimediaworks.lilac.taskpanel") {
        bottomFound = true;
    }
}

if (!topFound) {
    // keep widget list synced with the layout.js
    loadTemplate("com.oniimediaworks.lilac.defaultStatusBar");
}
if (!bottomFound) {
    loadTemplate("com.oniimediaworks.lilac.defaultNavigationPanel");
}
