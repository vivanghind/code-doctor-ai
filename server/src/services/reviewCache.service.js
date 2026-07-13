const CACHE_TTL = 10 * 60 * 1000; // 10 minutes

const cache = new Map();

const get = (key) => {
    const cachedItem = cache.get(key);

    if (!cachedItem) {
        return null;
    }

    const isExpired =
        Date.now() - cachedItem.createdAt > CACHE_TTL;

    if (isExpired) {
        cache.delete(key);
        return null;
    }

    return cachedItem.data;
};

const set = (key, data) => {
    cache.set(key, {
        data,
        createdAt: Date.now(),
    });
};

const clear = () => {
    cache.clear();
};

module.exports = {
    get,
    set,
    clear,
};