using UnityEngine;
using System.Collections;
using TMPro;

public class BalloonSpawner : MonoBehaviour
{
    [SerializeField] private GameObject balloonPrefab;
    [SerializeField] private Camera mainCam;
    private char[] alphabet =
    {
        'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l',
        'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x',
        'y', 'z'
    };

    void Start()
    {
        StartCoroutine(SpawnBalloons("what"));
    }

    public void Spawn(string word)
    {
        StartCoroutine(SpawnBalloons(word));
    }

    IEnumerator SpawnBalloons(string word)
    {
        while (true)
        {
            float x = Random.Range(0.1f, 0.9f);
            float y = Random.Range(-0.30f, -0.15f);

            Vector2 position = mainCam.ViewportToWorldPoint(new Vector2(x, y));
            GameObject balloon = Instantiate(balloonPrefab, position, Quaternion.identity);
            TextMeshPro textMeshPro = balloon.transform.Find("Letter").GetComponent<TextMeshPro>();

            textMeshPro.text = alphabet[Random.Range(0, 25)].ToString();
            balloon.name = "Balloon " + textMeshPro.text;   
            yield return new WaitForSeconds(2);
        }
    }
}
