public class Dummy_WrapperClass {
    public List<products> products;
    public Integer total;
    public Integer skip;
    public Integer limitCount;

    public class products {
        public Integer id;
        public String title;
        public Decimal price;

    }

    public static Dummy_WrapperClass parse(String json) {
        json = json.replace('"limit":', '"limitCount":');
        return (Dummy_WrapperClass) System.JSON.deserialize(json, Dummy_WrapperClass.class);

    }
}