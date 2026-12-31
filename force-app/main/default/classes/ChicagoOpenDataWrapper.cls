public class ChicagoOpenDataWrapper{
	public String inspection_id;	//2551234
	public String dba_name;	//CHICAGO RESTAURANT
	public String facility_type;	//Restaurant
	public String inspection_date;	//2025-06-10T00:00:00.000
	public String results;	//Pass
    public String count;



	public static List<ChicagoOpenDataWrapper> parse(String json){
		return (List<ChicagoOpenDataWrapper>) System.JSON.deserialize(json, List<ChicagoOpenDataWrapper>.class);
	}
}