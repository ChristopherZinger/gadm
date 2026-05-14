import { writable } from "svelte/store";

export const _userProvidedGeometry = writable<GeoJSON.Feature[] | null>(null);

export const  userProvidedGeometry = {
    subscribe: _userProvidedGeometry.subscribe,
    set: _userProvidedGeometry.set, 
    append: (feature: GeoJSON.Feature) => {
        _userProvidedGeometry.update((features) => {
            return [...(features ?? []), feature];
        });
    },
}