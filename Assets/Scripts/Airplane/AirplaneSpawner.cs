using UnityEngine;
using System.Collections;

public class AirplaneSpawner : MonoBehaviour
{
    [SerializeField] private GameObject airplanePrefab;
    [SerializeField] private Camera mainCam;
    
    void Start()
    {
        StartCoroutine(SpawnAirplanes());
    }

    IEnumerator SpawnAirplanes()
    {
        while (true)
        {
            float x = Random.Range(-1f, 0f);
            float y = Random.Range(1f, 0.5f);

            Vector2 position = mainCam.ViewportToWorldPoint(new Vector2(x, y));
            GameObject airplane = Instantiate(airplanePrefab, position, Quaternion.identity);
            airplane.name = "Airplane";   
            int spawnInterval = Random.Range(15, 25);

            yield return new WaitForSeconds(spawnInterval);
        }
    }
}
