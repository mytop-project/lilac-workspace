#!/usr/bin/env python3
# SPDX-License-Identifier: LGPL-2.0-or-later
#
# Source-contract regression test for the Folio launcher lockLayout context menus.
#
# This inspects QML source text only, using the Python standard library.
# It is source-contract evidence, NOT native Qt/QML execution.
#
# Run from the repository root:
#   python3 -I tests/folio-context-menu/test_lock_layout.py

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
QML = ROOT / 'containments' / 'homescreens' / 'folio' / 'qml'

GUARD = 'if (folio.FolioSettings.lockLayout) return;'
ENABLED_UNLOCKED = '!folio.FolioSettings.lockLayout'

def read(rel):
    text = (QML / rel).read_text(encoding='utf-8')
    # drop // comments so they cannot satisfy or confuse the checks
    return re.sub(r'//[^\n]*', '', text)


def block_from(text, start):
    # return the {...} block whose opening brace is the first one at/after start
    open_idx = text.index('{', start)
    depth = 0
    in_string = False
    for i in range(open_idx, len(text)):
        ch = text[i]
        if ch == '"':
            in_string = not in_string
        elif in_string:
            continue
        elif ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0:
                return text[open_idx:i + 1]
    raise AssertionError('unbalanced braces')


def component(text, comp_id):
    idx = text.index('id: ' + comp_id)
    return block_from(text, text.rindex('Component', 0, idx))


def blocks(text, header):
    return [block_from(text, m.start()) for m in re.finditer(header, text)]


def handler(block, name):
    # body of a QML signal handler, either `name: { ... }` or `name: expression`
    m = re.search(r'\b' + name + r'\s*:\s*', block)
    assert m, name + ' handler not found'
    rest = block[m.end():]
    if rest.startswith('{'):
        return block_from(rest, 0)[1:-1].strip()
    return rest.split('\n', 1)[0].strip()


def action_info(action):
    text = re.search(r'text:\s*i18n\("([^"]*)"\)', action)
    enabled = re.search(r'enabled:\s*([^\n]+)', action)
    return (text.group(1) if text else None,
            enabled.group(1).strip() if enabled else None)


class FolioLockLayoutSourceContract(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fav = read('FavouritesBar.qml')
        cls.page = read('HomeScreenPage.qml')
        cls.folder_view = read('FolderView.qml')
        cls.dialog = read('private/ConfirmDeleteFolderDialogLoader.qml')

    def assert_guarded(self, body, mutation, what):
        self.assertTrue(body.startswith(GUARD),
                        what + ': lockLayout guard must be the first statement, got: ' + body)
        self.assertIn(mutation, body, what + ': expected ' + mutation)

    def check_remove_action(self, comp, label, call, guarded):
        actions = blocks(comp, r'Kirigami\.Action\s*\{')
        matches = [a for a in actions if re.search(r'\bonTriggered\s*:', a)
                   and call in handler(a, 'onTriggered')]
        self.assertEqual(len(matches), 1, 'expected one action for this existing removal path')
        text, enabled = action_info(matches[0])
        self.assertEqual(text, label)
        self.assertEqual(enabled, ENABLED_UNLOCKED)
        body = handler(matches[0], 'onTriggered')
        if guarded:
            self.assert_guarded(body, call, label)
        else:
            self.assertIn(call, body)

    def check_confirmation(self, comp, call):
        dialogs = blocks(comp, r'ConfirmDeleteFolderDialogLoader\s*\{')
        self.assertEqual(len(dialogs), 1)
        self.assert_guarded(handler(dialogs[0], 'onAccepted'), call, 'onAccepted')

    # ---- FavouritesBar ----

    def test_favourites_app_remove_label_and_gate(self):
        comp = component(self.fav, 'appComponent')
        self.check_remove_action(comp, 'Remove from favourites',
                                 'folio.FavouritesModel.removeEntry(delegate.index)', False)

    def test_favourites_folder_press_and_hold_guard(self):
        comp = component(self.fav, 'folderComponent')
        self.assert_guarded(handler(comp, 'onPressAndHold'),
                            'startDelegateFavouritesDrag', 'favourites folder onPressAndHold')

    def test_favourites_folder_remove_action_gate(self):
        comp = component(self.fav, 'folderComponent')
        self.check_remove_action(comp, 'Remove folder', 'deleteDialog.open()', True)

    def test_favourites_folder_confirmation_callback(self):
        comp = component(self.fav, 'folderComponent')
        self.check_confirmation(comp, 'folio.FavouritesModel.removeEntry(delegate.index)')

    # ---- HomeScreenPage ----

    def test_page_app_remove_label_and_gate(self):
        comp = component(self.page, 'appComponent')
        self.check_remove_action(comp, 'Remove from Home screen',
                                 'delegate.removeSelf()', False)

    def test_page_folder_press_and_hold_guard(self):
        comp = component(self.page, 'folderComponent')
        self.assert_guarded(handler(comp, 'onPressAndHold'),
                            'startDelegatePageDrag', 'page folder onPressAndHold')

    def test_page_folder_remove_action_gate(self):
        comp = component(self.page, 'folderComponent')
        self.check_remove_action(comp, 'Remove folder', 'deleteDialog.open()', True)

    def test_page_folder_confirmation_callback(self):
        comp = component(self.page, 'folderComponent')
        self.check_confirmation(comp, 'delegate.removeSelf()')

    # ---- FolderView ----

    def test_folder_view_app_remove_label_and_gate(self):
        comp = component(self.folder_view, 'appComponent')
        self.check_remove_action(comp, 'Remove from folder',
                                 'root.folder.removeDelegate(delegate.index)', False)

    # ---- confirmation dialog ----

    def test_confirmation_text_and_dialog_behaviour(self):
        subtitle = re.search(r'subtitle:\s*i18n\("([^"]*)"\)', self.dialog)
        self.assertIsNotNone(subtitle)
        self.assertIn('from the launcher', subtitle.group(1))
        self.assertIn('stay installed', subtitle.group(1))
        # existing dialog behaviour is preserved
        self.assertIn('title: i18n("Confirm Folder Deletion")', self.dialog)
        self.assertIn('standardButtons: Kirigami.Dialog.Yes | Kirigami.Dialog.Cancel', self.dialog)
        self.assertIn('onAccepted: root.accepted()', self.dialog)
        self.assertIn('onClosed: root.active = false', self.dialog)


if __name__ == '__main__':
    unittest.main()
