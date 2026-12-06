<template>
    <div class="flex items-center gap-8 px-6 lg:px-0 py-4 lg:py-0 border-t lg:border-t-0 border-primary-400 flex-row">
        <div class="w-full lg:w-auto">
            <i class="pi pi-bell text-xl! leading-normal! text-primary-contrast/90 cursor-pointer" />
        </div>
        <div v-if="userLoaded" class="flex items-center justify-between gap-8 w-full lg:w-auto">
            <a
                v-styleclass="{
                    selector: '#app-sidebar-6',
                    enterFromClass: 'hidden',
                    enterActiveClass: 'animate-fadeinleft',
                    leaveToClass: 'hidden',
                    leaveActiveClass: 'animate-fadeoutleft',
                    hideOnOutsideClick: true
                }"
                class="cursor-pointer flex items-center justify-center lg:hidden text-surface-700 dark:text-surface-100 mr-auto"
            >
                <i class="pi pi-bars text-xl! leading-none!" />
            </a>
            <i class="pi pi-bell text-xl! leading-tight! text-surface-500 dark:text-surface-400 cursor-pointer" />
            <div class="flex layout-profile-name gap-1 cursor-pointer mr-2" @click="toggle">
                <span class="mt-1">{{ userInfo.name }}</span>
                <img src="https://primefaces.org/cdn/primevue/images/avatar/amyelsner.png" class="w-8 h-8 rounded-full cursor-pointer" />
            </div>
            <Menu ref="menu" id="overlay_menu" :model="menuItems" :popup="true" />
        </div>
    </div>
</template>
<script setup lang="ts">
import cs from "cupparis-primevue";
import {userApp} from  "../../stores/userApp";
import { useRouter } from 'vue-router'
import { ref, onMounted } from 'vue';
  import { useRoute } from 'vue-router';
  const route = useRoute();
  const menu = ref();

interface UserRole {
    name?: string;
}

interface UserInfo {
    name?: string;
    mainrole?: UserRole | null;
}

const userInfo = ref<UserInfo>({});
const userLoaded = ref(false);
const router = useRouter();
const menuPath = ref([]);
const menuItems = ref([
    {
        label: '',
        items: [
            {
                label: 'Profilo',
                icon: 'pi pi-refresh',
                command() {
                    router.push('/auth/profilo')
                }
            },
            {
                label: 'Logout',
                icon: 'pi pi-upload',
                command() {
                    router.push('/auth/logout')
                }
            }
        ]
    }
]);

onMounted(() => {
    setUserMenu();
})

function setUserMenu() {
    userApp().getUserInfo().then(() => {
        if (userApp().isLogged()) {
            console.debug('userInfo',userApp().userInfo);
            userInfo.value = userApp().userInfo;
            let menuTitle = userInfo.value.mainrole?.name ?? '';
            if (isDev()) {
                menuTitle+=' Dev';
            }
            menuItems.value[0].label =  menuTitle;
            userLoaded.value = true;
        }
        
    })
}

function isDev() {
    return (import.meta.env.VITE_MODE === 'dev')
}

const toggle = (event: MouseEvent) => {
    menu.value.toggle(event);
};
</script>