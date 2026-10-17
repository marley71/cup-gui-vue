<script setup lang="ts">
import { ref, onMounted } from 'vue';
import { IonPage } from '@ionic/vue';
import LoginComponent from "./includes/LoginComponent.vue";

const loginProdUrl = ref('/login-web');
const loginDevUrl = ref('/api/login');
const loginUrl = ref('/api/login');
const returnUrl = ref<string | undefined>(undefined);
const csrfToken = ref('');
const isProd = ref(import.meta.env.PROD);

onMounted (() => {
  const selector = document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]');
  csrfToken.value = selector?.content ?? '';
  if (! isProd.value) {
    loginUrl.value = loginDevUrl.value;
  } else {
    loginUrl.value = loginProdUrl.value;
    const envReturn = import.meta.env.VITE_RETURN_URL_LOGIN;
    returnUrl.value = typeof envReturn === 'string' ? envReturn : undefined;
  }
});
</script>

<template>
  <ion-page>
  <div class="bg-surface-50 dark:bg-surface-950 px-6 py-20 md:px-20 lg:px-80">
    <div class="bg-surface-0 dark:bg-surface-900 p-8 md:p-12 shadow-sm rounded-2xl w-full max-w-[48rem] mx-auto flex flex-col gap-8">
        <LoginComponent :loginUrl="loginUrl" :returnUrl="returnUrl" />
    </div>
  </div>
  </ion-page>
</template>

<style scoped></style>
