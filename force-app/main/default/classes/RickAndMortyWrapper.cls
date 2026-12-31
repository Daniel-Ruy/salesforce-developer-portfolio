public class RickAndMortyWrapper {
    public info info;
    public List<results> results;

    public class info {
        public Integer count;
        public Integer pages;
        public String next;
    }

    public class origin {
        public String name;
        public String url;
    }

    public class results {
        public Integer id;
        public String name;
        public String status;
        public String species;
        public String gender;
        public origin origin;
    }

    public static RickAndMortyWrapper parse(String json) {
        return (RickAndMortyWrapper) System.JSON.deserialize(json, RickAndMortyWrapper.class);
    }
}