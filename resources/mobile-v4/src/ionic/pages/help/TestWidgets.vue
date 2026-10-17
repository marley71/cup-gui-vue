<template>
    <div class="grid grid-cols-1">
        <WidgetsPage></WidgetsPage>
    </div>
</template>

<script>

import cupparisPrimevue from 'cupparis-primevue';

const WidgetsPage = cupparisPrimevue.WidgetsPage;
export default {
    name: "TestWidgets",
    components: {WidgetsPage},
}
</script>

<style scoped>

</style>
