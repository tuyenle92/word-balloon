using UnityEngine;
using System.Collections;
class BirdSpawner: MonoBehaviour
{
    [SerializeField] private GameObject birdPrefab;
    [SerializeField] private Camera mainCam;

    void Start()
    {
        StartCoroutine(SpawnBirds());
    }
    
    IEnumerator SpawnBirds()
    {
        while (true)
        {
            float x = Random.Range(1f, 1.2f);
            float y = Random.Range(0.6f, 0f);

            Vector2 position = mainCam.ViewportToWorldPoint(new Vector2(x, y));
            GameObject airplane = Instantiate(birdPrefab, position, Quaternion.identity);
            airplane.name = "Bird";   
            int spawnInterval = Random.Range(5, 20);

            yield return new WaitForSeconds(spawnInterval);
        }
    }
}