using System.Linq;
using UnityEngine;
using UnityEngine.Splines;
public class WingFlapAnimation : MonoBehaviour
{
    [SerializeField] private float amplitude = 45f;
    [SerializeField] private float frequency = 10f;
    private SplineContainer splineContainer;

    private Quaternion restRotation;
    private float elapsedTime;

    void Start()
    {
        splineContainer = GetComponent<SplineContainer>();
        restRotation = transform.localRotation;
        Debug.Log(splineContainer.Splines.ToArray().Length);
    }

    void Update()
    {
        elapsedTime += Time.deltaTime;

        float angle = amplitude * Mathf.Sin(
            2f * Mathf.PI * frequency * elapsedTime
        );

        transform.localRotation = restRotation * Quaternion.Euler(angle, 0f, 0f);
    }
}