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


FOLIO = ROOT / 'containments' / 'homescreens' / 'folio'


def read_src(name):
    text = (FOLIO / name).read_text(encoding='utf-8')
    return re.sub(r'//[^\n]*', '', text)


class FolioAppManagementSourceContract(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.cpp = read_src('folioapplication.cpp')
        cls.hdr = read_src('folioapplication.h')
        cls.cmake = (FOLIO / 'CMakeLists.txt').read_text(encoding='utf-8')
        cls.loader = read('private/ContextMenuLoader.qml')
        cls.fav = read('FavouritesBar.qml')
        cls.page = read('HomeScreenPage.qml')
        cls.folder_view = read('FolderView.qml')

    def guarded_body(self):
        start = self.cpp.index('#ifdef LILAC_HAS_APPLICATION_MANAGEMENT\nnamespace')
        return self.cpp[start:]

    # ---- CMake: existing option only, library linked only when ON ----

    def test_cmake_links_library_only_when_option_on(self):
        m = re.search(r'if\(LILAC_RAINBOW_WORKSPACE\)(.*?)endif\(\)', self.cmake, re.S)
        self.assertIsNotNone(m)
        body = m.group(1)
        self.assertIn('${LILAC_WORKSPACE_TARGET}', body)
        self.assertIn('LILAC_HAS_APPLICATION_MANAGEMENT', body)
        # nothing links the workspace target or defines the macro outside the guard
        outside = self.cmake.replace(m.group(0), '')
        self.assertNotIn('LILAC_WORKSPACE_TARGET', outside)
        self.assertNotIn('LILAC_HAS_APPLICATION_MANAGEMENT', outside)

    def test_no_new_option_or_second_resolver(self):
        self.assertNotIn('option(', self.cmake)
        self.assertNotIn('QDBusInterface', self.cpp)
        self.assertNotIn('QProcess', self.cpp)

    # ---- C++ adapter ----

    def test_shared_header_only_included_under_macro(self):
        inc = self.cpp.index('#include <applicationmanagement.h>')
        before = self.cpp[:inc]
        self.assertEqual(before.count('#ifdef LILAC_HAS_APPLICATION_MANAGEMENT'), 1)
        self.assertTrue(before.rstrip().endswith('#ifdef LILAC_HAS_APPLICATION_MANAGEMENT'))
        self.assertNotIn('applicationmanagement.h', self.hdr)
        self.assertNotIn('KWorkSpace', self.hdr)

    def test_shared_api_only_used_inside_macro(self):
        for m in re.finditer(r'KWorkSpace::', self.cpp):
            before = self.cpp[:m.start()]
            self.assertGreater(before.rfind('#ifdef LILAC_HAS_APPLICATION_MANAGEMENT'),
                               before.rfind('#endif'),
                               'KWorkSpace use outside the compile guard')

    def test_snapshot_uses_exact_storage_id_and_shared_api(self):
        body = self.cpp[self.cpp.index('QVariantList FolioApplication::managementActions()'):
                        self.cpp.index('bool FolioApplication::openManagement')]
        self.assertNotIn('KService::serviceByStorageId', body)
        self.assertIn('KWorkSpace::resolveApplicationIdentity(m_storageId)', body)
        self.assertIn('identity.storageId != m_storageId', body)
        self.assertIn('KWorkSpace::capabilities(identity)', body)
        self.assertIn('caps.canViewInSoftwareManager', body)
        self.assertIn('caps.canManagePermissions', body)
        self.assertIn('caps.softwareManagerIcon', body)
        self.assertIn('QVariant::fromValue(identity)', body)
        self.assertIn('i18n("View in Software Manager…")', body)
        self.assertIn('i18n("Application Permissions…")', body)

    def test_open_revalidates_then_delegates_to_shared_open(self):
        body = self.cpp[self.cpp.index('bool FolioApplication::openManagement'):]
        self.assertIn('canConvert<KWorkSpace::ApplicationIdentity>', body)
        self.assertIn('identity.storageId != m_storageId', body)
        self.assertNotIn('KService::serviceByStorageId', body)
        self.assertNotIn('resolveApplicationIdentity', body)
        self.assertIn('return KWorkSpace::open(identity, KWorkSpace::ApplicationManagementAction::ViewInSoftwareManager)', body)
        self.assertIn('return KWorkSpace::open(identity, KWorkSpace::ApplicationManagementAction::ManagePermissions)', body)
        self.assertNotRegex(body.lower(), r'uninstall|remove')

    def test_off_build_exposes_no_actions(self):
        mgmt = self.cpp[self.cpp.index('QVariantList FolioApplication::managementActions()'):
                        self.cpp.index('bool FolioApplication::openManagement')]
        self.assertRegex(mgmt, r'QVariantList result;\s*#ifdef LILAC_HAS_APPLICATION_MANAGEMENT')
        self.assertTrue(mgmt.rstrip().endswith('return result;\n}'))
        off = self.cpp[self.cpp.index('#else\n    Q_UNUSED(action)'):]
        self.assertIn('return false;', off)

    def test_invokables_declared(self):
        self.assertIn('Q_INVOKABLE QVariantList managementActions();', self.hdr)
        self.assertIn('Q_INVOKABLE bool openManagement(const QString &action, const QVariant &identity);', self.hdr)

    # ---- ContextMenuLoader snapshot lifecycle ----

    def test_loader_snapshots_on_open_and_clears_on_close(self):
        self.assertIn('root.application.managementActions()', self.loader)
        for fn in ('open', 'openManagementOnly'):
            body = block_from(self.loader, self.loader.index('function ' + fn + '()'))
            self.assertIn('snapshotManagement()', body)
        closed = handler(self.loader[self.loader.index('sourceComponent'):], 'onClosed')
        self.assertIn('root.managementActions = []', closed)
        self.assertIn('root.managementOnly = false', closed)
        self.assertIn('root.active = false', closed)

    def test_loader_open_management_only_needs_real_actions(self):
        body = block_from(self.loader, self.loader.index('function openManagementOnly()'))
        self.assertIn('root.managementActions.length === 0', body)
        self.assertIn('return false', body)
        self.assertIn('root.managementOnly = true', body)

    def test_loader_menu_items_use_snapshot_and_open_management(self):
        self.assertIn('model: root.managementActions', self.loader)
        self.assertIn('icon.name: modelData.icon', self.loader)
        self.assertIn('root.application.openManagement(modelData.action, modelData.identity)', self.loader)
        # layout actions are hidden in management-only mode, never reused for it
        self.assertIn('model: root.managementOnly ? [] : root.actions', self.loader)

    # ---- the three app menus ----

    def app_comp(self, text):
        return component(text, 'appComponent')

    def test_app_menus_pass_application_and_lock_branch(self):
        for text in (self.fav, self.page, self.folder_view):
            comp = self.app_comp(text)
            loaders = blocks(comp, r'\bContextMenuLoader\s*\{')
            self.assertEqual(len(loaders), 1)
            self.assertIn('application: appDelegate.application', loaders[0])
            body = handler(comp, 'onPressAndHold')
            self.assertTrue(body.startswith('if (folio.FolioSettings.lockLayout) {'))
            lock_branch = block_from(body, body.index('{'))
            self.assertIn('contextMenu.openManagementOnly()', lock_branch)
            self.assertIn('return;', lock_branch)
            # locked branch never starts a drag
            self.assertNotIn('startDelegate', lock_branch)
            self.assertNotIn('prepareStartDelegateDrag', lock_branch)
            # unlocked path still drags then opens the normal menu
            rest = body[len(lock_branch) + body.index('{'):]
            self.assertIn('startDelegate', rest)
            self.assertIn('contextMenu.open();', rest)
            # right click uses the same normal open path (snapshot included)
            self.assertIn('contextMenu.open();', handler(comp, 'onRightMousePress'))

    def test_folder_menus_have_no_management(self):
        for text in (self.fav, self.page):
            comp = component(text, 'folderComponent')
            self.assertNotIn('application:', comp)
            self.assertNotIn('openManagementOnly', comp)

    def test_no_new_ui_surface_or_fake_actions(self):
        for text in (self.fav, self.page, self.folder_view, self.loader):
            self.assertNotIn('uninstall', text.lower())
        self.assertNotIn('ApplicationIdentity', self.loader)


if __name__ == '__main__':
    unittest.main()
