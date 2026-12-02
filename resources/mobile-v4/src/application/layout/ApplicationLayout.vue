<script setup>
import TabLayout from './TabLayout.vue'
import templateConfig from '../config/templateConfig.json'
// import SidebarGroupedLayout from "./SidebarGroupedLayout.vue";
import TopbarLayout from "./TopbarLayout.vue";
// import SidebarGroupedLayout2 from "./SidebarGroupedLayout2.vue";
</script>

<template>
    <!-- <SidebarLayout v-if="templateConfig.layout==='SidebarLayout'"></SidebarLayout>
    <SidebarGroupedLayout v-else-if="templateConfig.layout==='SidebarGroupedLayout'"></SidebarGroupedLayout>
    <SidebarGroupedLayout2 v-else-if="templateConfig.layout==='SidebarGroupedLayout2'"></SidebarGroupedLayout2>
     -->
    <TabLayout v-if="templateConfig.layout==='TabLayout'"></TabLayout>
    <TopbarLayout v-else-if="templateConfig.layout==='TopbarLayout'"></TopbarLayout>
    <div v-else>Template applicazione non trovato</div>
</template>

<style scoped>

</style>