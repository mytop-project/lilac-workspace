import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import plasma.applet.com.oniimediaworks.lilac.homescreen.folio as Folio
import "../../containments/homescreens/folio/qml" as Drawer

Item {
    id: stage
    width: 360; height: 640
    Folio.HomeScreen { id: fixtureHome }
    Rectangle {
        anchors.fill: parent
        color: windowRoles.background
        Drawer.AppDrawerHeader {
            id: header
            folio: fixtureHome
            width: parent.width
        }
    }
    Item {
        id: windowRoles
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        readonly property color background: Kirigami.Theme.backgroundColor
        readonly property color text: Kirigami.Theme.textColor
        readonly property color high: Kirigami.Theme.highlightColor
        readonly property color highText: Kirigami.Theme.highlightedTextColor
    }
    Item {
        id: viewRoles
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.View
        readonly property color background: Kirigami.Theme.backgroundColor
        readonly property color alternate: Kirigami.Theme.alternateBackgroundColor
        readonly property color text: Kirigami.Theme.textColor
        readonly property color high: Kirigami.Theme.highlightColor
        readonly property color highText: Kirigami.Theme.highlightedTextColor
    }
    TestCase {
        name: "NativeDrawerPalette"
        when: windowShown
        function luminance(c) {
            function lin(v) { return v <= 0.04045 ? v/12.92 : Math.pow((v+0.055)/1.055,2.4) }
            return 0.2126*lin(c.r)+0.7152*lin(c.g)+0.0722*lin(c.b)
        }
        function contrast(a,b) {
            const la=luminance(a), lb=luminance(b)
            return (Math.max(la,lb)+0.05)/(Math.min(la,lb)+0.05)
        }
        function test_nativePalette() {
            verify(waitForRendering(header))
            verify(fixtureExpectsLight ? luminance(viewRoles.background)>0.5 : luminance(viewRoles.background)<0.5, "expected actual light/dark palette")
            compare(header.searchField.color,viewRoles.text)
            compare(header.searchField.placeholderTextColor,viewRoles.text)
            compare(header.searchField.selectionColor,viewRoles.high)
            compare(header.searchField.selectedTextColor,viewRoles.highText)
            tryCompare(header.searchField.background,"color",header.searchField.hovered?viewRoles.alternate:viewRoles.background)
            compare(header.searchField.background.color.a,1)
            verify(contrast(viewRoles.background,viewRoles.text)>=4.5)
            compare(header.tabbar.backgroundColor,windowRoles.background)
            compare(header.tabbar.textColor,windowRoles.text)
            compare(header.tabbar.highlightColor,windowRoles.high)
            compare(header.tabbar.highlightedTextColor,windowRoles.highText)
            verify(contrast(windowRoles.background,windowRoles.text)>=4.5)
            const selected=findChild(header.tabbar,"selectedCategoryPill")
            verify(selected !== null)
            tryCompare(selected,"color",windowRoles.high)
            compare(findChild(header.tabbar,"selectedCategoryLabel").color,windowRoles.highText)
            compare(findChild(header.tabbar,"unselectedCategoryLabel").color,windowRoles.text)
        }
        function test_responsive_data() {
            return [{tag:"portrait",w:360,h:640},{tag:"landscape",w:853,h:480}]
        }
        function test_responsive(row) {
            stage.width=row.w; stage.height=row.h
            verify(waitForRendering(header))
            verify(header.searchField.width > 0)
            verify(header.tabbar.width > 0)
            verify(header.searchField.width <= stage.width)
            verify(header.tabbar.width <= stage.width)
            const selected=findChild(header.tabbar,"selectedCategoryPill")
            verify(selected.width > 0)
            const image=grabImage(header)
            verify(image.width > 0 && image.height > 0)
        }
        function test_navigation() {
            fixtureHome.HomeScreenState.openAppDrawer()
            header.currentCategoryIndex=0
            header.focusTabBar()
            tryCompare(header.tabbar,"activeFocus",true)
            compare(header.tabbar.keyboardFocus,true)
            compare(findChild(header.tabbar,"selectedCategoryPill").border.width,2)
            keyClick(Qt.Key_Right)
            compare(header.currentCategoryIndex,1)
            compare(fixtureHome.HomeScreenState.currentAppDrawerPage,1)
            mouseClick(header.tabbar, header.tabbar.width/4, header.tabbar.height/2)
            compare(header.currentCategoryIndex,0)
            compare(header.tabbar.keyboardFocus,false)
            compare(findChild(header.tabbar,"selectedCategoryPill").border.width,0)
            keyClick(Qt.Key_Right)
            compare(header.currentCategoryIndex,1)
            header.focusSearchBar()
            tryCompare(header.searchField,"activeFocus",true)
            compare(header.searchField.background.border.width,2)
            keyClick(Qt.Key_G)
            compare(header.searchText,"g")
            compare(fixtureHome.HomeScreenState.currentAppDrawerPage,0)
            fixtureHome.HomeScreenState.closeAppDrawer()
            compare(header.searchText,"")
        }
    }
}
