<template>
  <div id="menu-sidebar" class="menu-sidebar">
    <ion-accordion-group
      :value="openedLevel1"
      :multiple="true"
      expand="inset"
      @ionChange="onAccordionChangeLevel1"
    >
      <template v-for="mainItem in menu" :key="mainItem.mId">
        <!-- Voce con sotto-menu (accordion) -->
        <ion-accordion v-if="mainItem.items" :value="String(mainItem.mId)">
          <ion-item slot="header" class="menu-group-header">
            <ion-label>{{ mainItem.label }}</ion-label>
          </ion-item>
          <div class="accordion-content" slot="content">
            <ion-list lines="none" class="menu-inner-list">
              <template v-for="child in mainItem.items" :key="child.mId">
                <!-- Link interno (router) -->
                <ion-item
                  v-if="child.to"
                  button
                  :router-link="child.to"
                  @click="closeMenu"
                  class="menu-item"
                  :class="{ highlight: isRouteActive(child.to) }"
                >
                  <i v-if="child.icon" :class="child.icon" class="menu-icon" slot="start" />
                  <ion-icon v-else :icon="documentTextOutline" slot="start" />
                  <ion-label>{{ child.label }}</ion-label>
                </ion-item>
                <!-- Link esterno -->
                <ion-item
                  v-else-if="child.href"
                  button
                  :href="child.href"
                  :target="child.target || '_self'"
                  class="menu-item"
                >
                  <i v-if="child.icon" :class="child.icon" class="menu-icon" slot="start" />
                  <ion-icon v-else :icon="openOutline" slot="start" />
                  <ion-label>{{ child.label }}</ion-label>
                </ion-item>
                <!-- Sotto-voce con sotto-menu (accordion annidato) -->
                <template v-else>
                  <ion-accordion-group
                    :value="openedLevel2"
                    :multiple="true"
                    expand="compact"
                    class="nested-accordion"
                    @ionChange="(ev) => onAccordionChangeLevel2(ev, [String(child.mId)])"
                  >
                    <ion-accordion :value="String(child.mId)">
                      <ion-item slot="header" class="menu-sub-header">
                        <ion-label>{{ child.label }}</ion-label>
                      </ion-item>
                      <ion-list lines="none" class="menu-inner-list" slot="content">
                        <ion-item
                          v-for="(item, idx) in child.items"
                          :key="`${child.mId}-${idx}`"
                          button
                          :router-link="item.to"
                          @click="closeMenu"
                          class="menu-item nested"
                          :class="{ highlight: isRouteActive(item.to) }"
                        >
                          <i v-if="item.icon" :class="item.icon" class="menu-icon" slot="start" />
                          <ion-icon v-else :icon="documentOutline" slot="start" />
                          <ion-label>{{ item.label }}</ion-label>
                        </ion-item>
                      </ion-list>
                    </ion-accordion>
                  </ion-accordion-group>
                </template>
              </template>
            </ion-list>
          </div>
        </ion-accordion>

        <!-- Voce singola (link diretto) -->
        <ion-item
          v-else
          button
          :router-link="mainItem.to"
          @click="closeMenu"
          class="menu-item menu-item-top"
          :class="{ highlight: isRouteActive(mainItem.to) }"
        >
          <i v-if="mainItem.icon" :class="mainItem.icon" class="menu-icon" slot="start" />
          <ion-icon v-else :icon="documentTextOutline" slot="start" />
          <ion-label>{{ mainItem.label }}</ion-label>
        </ion-item>
      </template>
    </ion-accordion-group>
  </div>
</template>

<script setup lang="ts">
import {
  IonAccordion,
  IonAccordionGroup,
  IonItem,
  IonLabel,
  IonList,
  IonIcon,
  menuController,
} from '@ionic/vue';
import { documentTextOutline, documentOutline, openOutline } from 'ionicons/icons';
import { computed, onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import menuSuperAdmin from '../../config/menuSuperAdmin';
import cs from 'cupparis-primevue';
import { SidebarGroupedStatus } from './SidebarGroupedStatus';
import {userApp} from "@/application/stores/userApp";

interface MenuItem {
  mId?: number;
  label?: string;
  icon?: string;
  to?: string;
  href?: string;
  target?: string;
  items?: MenuItem[];
}

const route = useRoute();
const menuStatus = SidebarGroupedStatus();
const user = ref({})
const menu = ref<MenuItem[]>([]);

function buildMenu() {
  let items: MenuItem[] = [];
  if (import.meta.env.VITE_MODE === 'dev') {
    items.push(menuSuperAdmin as MenuItem);
  }
  items = items.concat((cs.CrudVars.env.appMenu || []) as MenuItem[]);
  let mId = 0;
  for (let i = 0; i < items.length; i++) {
    items[i].mId = mId++;
    const subItems = items[i].items || [];
    for (let j = 0; j < subItems.length; j++) {
      subItems[j].mId = mId++;
    }
  }
  return items;
}



function isOpened(id: string | number | undefined) {
  const opened = menuStatus.opened as Record<string, boolean>;
  return Boolean(opened[String(id)]);
}

const openedLevel1 = computed(() => {
  return menu.value
    .filter((m) => m.items)
    .map((m) => String(m.mId))
    .filter((id) => isOpened(id));
});

const openedLevel2 = computed(() => {
  const ids: string[] = [];
  menu.value.forEach((m) => {
    const items = m.items || [];
    items.forEach((child) => {
      if (child.items && isOpened(child.mId)) {
        ids.push(String(child.mId));
      }
    });
  });
  return ids;
});

function onAccordionChangeLevel1(ev: CustomEvent) {
  const value = ev.detail.value as string[];
  if (!Array.isArray(value)) return;
  menu.value
    .filter((m) => m.items)
    .forEach((m) => {
      const id = m.mId as number;
      menuStatus.setOpen(id, value.includes(String(id)));
    });
}

function onAccordionChangeLevel2(ev: CustomEvent, groupIds: string[]) {
  const value = ev.detail.value as string[];
  if (!Array.isArray(value)) return;
  groupIds.forEach((id) => {
    menuStatus.setOpen(id, value.includes(id));
  });
}

function closeMenu() {
  menuController.close();
}

function isRouteActive(to?: string): boolean {
  if (!to) return false;
  const path = typeof to === 'object' && to !== null && 'path' in to ? (to as { path: string }).path : to;
  return route.path === path || route.path.startsWith(path + '/');
}

onMounted(() => {
    userApp().getUserInfo().then((userInfo) => {
        user.value = userInfo;
    });
    menu.value = buildMenu();
    console.debug('menuIon',menu.value)
  const path = route.path;
  setTimeout(() => {
    const container = document.getElementById('menu-sidebar');
    const elemento = document.querySelector(`a[href="${path}"], [router-link][href="${path}"]`);
    if (container && elemento) {
      const containerRect = container.getBoundingClientRect();
      const elementoRect = elemento.getBoundingClientRect();
      const isVisible =
        elementoRect.top >= containerRect.top && elementoRect.bottom <= containerRect.bottom;
      if (!isVisible) {
        elemento.scrollIntoView({ behavior: 'smooth', block: 'start', inline: 'nearest' });
      }
    }
  }, 200);
});
</script>

<style scoped>
.menu-sidebar {
  padding: 0.5rem;
  overflow-y: auto;
  height: 100%;
}

.menu-group-header,
.menu-sub-header {
  font-weight: 600;
}

.menu-item {
  --padding-start: 1rem;
  --min-height: 48px;
}

.menu-item.nested {
  --padding-start: 1.5rem;
  font-size: 0.9rem;
}

.menu-item-top {
  font-weight: 500;
}

.menu-icon {
  margin-inline-end: 1rem;
  font-size: 1.25rem;
  min-width: 1.5rem;
  text-align: center;
}

.menu-inner-list {
  padding-inline-start: 0;
}

.nested-accordion {
  margin-inline-start: 0.5rem;
}

.accordion-content ion-list {
  padding-bottom: 0.5rem;
}

:deep(.highlight) ion-label {
  font-weight: 700;
}

.menu-sidebar::-webkit-scrollbar {
  width: 4px;
}

.menu-sidebar::-webkit-scrollbar-thumb {
  background: rgba(0, 0, 0, 0.3);
  border-radius: 4px;
}
</style>
